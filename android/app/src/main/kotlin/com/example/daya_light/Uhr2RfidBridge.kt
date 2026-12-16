package com.example.daya_light

import android.os.Handler
import android.os.Looper
import android.util.Log
import com.gg.reader.api.dal.GClient
import com.gg.reader.api.dal.HandlerTagEpcLog
import com.gg.reader.api.dal.HandlerTagEpcOver
import com.gg.reader.api.dal.HandlerTcpDisconnected
import com.gg.reader.api.protocol.gx.EnumG
import com.gg.reader.api.protocol.gx.LogBaseEpcInfo
import com.gg.reader.api.protocol.gx.LogBaseEpcOver
import com.gg.reader.api.protocol.gx.MsgBaseGetPower
import com.gg.reader.api.protocol.gx.MsgBaseInventoryEpc
import com.gg.reader.api.protocol.gx.MsgBaseSetPower
import com.gg.reader.api.protocol.gx.MsgBaseStop
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Hashtable
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Native Android bridge wrapping the UHR2 GClient serial RFID SDK.
 *
 * All blocking serial/SDK operations execute on a dedicated single-thread
 * executor so the Flutter UI thread is never blocked. Event callbacks are
 * marshaled back onto the Android main thread for Flutter EventChannel sinks.
 */
class Uhr2RfidBridge(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {

    companion object {
        private const val TAG = "Uhr2RfidBridge"
        const val METHOD_CHANNEL = "com.virtualsphere.inventory/rfid_methods"
        const val EVENTS_CHANNEL = "com.virtualsphere.inventory/rfid_events"
        const val STATE_CHANNEL = "com.virtualsphere.inventory/rfid_state"
        const val TRIGGER_CHANNEL = "com.virtualsphere.inventory/rfid_trigger"

        private const val SERIAL_PORT = "/dev/ttyS3"
        private const val CONNECT_TIMEOUT_MS = 1000
        private val BAUD_RATES = intArrayOf(460800, 115200)
        const val TRIGGER_KEY_CODE = 619
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()

    private val client = GClient()
    private val isConnected = AtomicBoolean(false)
    private val isReading = AtomicBoolean(false)
    private var currentState: String = "disconnected"

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val eventsChannel = EventChannel(messenger, EVENTS_CHANNEL)
    private val stateChannel = EventChannel(messenger, STATE_CHANNEL)
    private val triggerChannel = EventChannel(messenger, TRIGGER_CHANNEL)

    @Volatile
    private var tagEventSink: EventChannel.EventSink? = null

    @Volatile
    private var stateEventSink: EventChannel.EventSink? = null

    @Volatile
    private var triggerEventSink: EventChannel.EventSink? = null

    init {
        methodChannel.setMethodCallHandler(this)

        eventsChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                tagEventSink = events
            }

            override fun onCancel(arguments: Any?) {
                tagEventSink = null
            }
        })

        stateChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                stateEventSink = events
                emitState(currentState, null)
            }

            override fun onCancel(arguments: Any?) {
                stateEventSink = null
            }
        })

        triggerChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                triggerEventSink = events
            }

            override fun onCancel(arguments: Any?) {
                triggerEventSink = null
            }
        })
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "connect" -> connect(result)
            "disconnect" -> disconnect(result)
            "startReading" -> startReading(result)
            "stopReading" -> stopReading(result)
            "getConnectionState" -> result.success(currentState)
            "getPower" -> getPower(result)
            "setPower" -> {
                val powerDbm = call.argument<Int>("powerDbm")
                if (powerDbm == null) {
                    result.error("INVALID_ARGUMENT", "powerDbm is required", null)
                } else {
                    setPower(powerDbm, result)
                }
            }
            else -> result.notImplemented()
        }
    }

    fun onHardwareTrigger(keyCode: Int) {
        if (keyCode == TRIGGER_KEY_CODE) {
            mainHandler.post {
                triggerEventSink?.success(
                    mapOf(
                        "keyCode" to keyCode,
                        "timestamp" to System.currentTimeMillis()
                    )
                )
            }
        }
    }

    private fun connect(result: MethodChannel.Result) {
        executor.execute {
            if (isConnected.get()) {
                postSuccess(result, true)
                return@execute
            }

            emitState("connecting", null)

            try {
                val powered = PowerUtil.power("1")
                if (!powered) {
                    Log.w(TAG, "UHF power node write failed; attempting serial open anyway")
                }

                var opened = false
                for (baud in BAUD_RATES) {
                    val portString = "$SERIAL_PORT:$baud"
                    Log.d(TAG, "Attempting openAndroidSerial($portString, $CONNECT_TIMEOUT_MS)")
                    val ok = client.openAndroidSerial(portString, CONNECT_TIMEOUT_MS)
                    if (ok) {
                        val stop = MsgBaseStop()
                        client.sendSynMsg(stop)
                        if (stop.rtCode.toInt() == 0) {
                            Log.i(TAG, "Connected to UHR2 reader at $portString")
                            opened = true
                            break
                        } else {
                            Log.w(TAG, "MsgBaseStop failed at $portString: code=${stop.rtCode}")
                            client.close()
                        }
                    }
                }

                if (!opened) {
                    PowerUtil.power("0")
                    emitState("error", "Could not connect to the UHR2 RFID reader.")
                    postError(
                        result,
                        "CONNECT_FAILED",
                        "Could not connect to the UHR2 RFID reader. Verify hardware and try again."
                    )
                    return@execute
                }

                attachCallbacks()
                isConnected.set(true)
                isReading.set(false)
                emitState("connected", null)
                postSuccess(result, true)
            } catch (e: Exception) {
                Log.e(TAG, "Exception while connecting UHR2 reader", e)
                safeCloseClient()
                PowerUtil.power("0")
                emitState("error", "RFID reader connection failed.")
                postError(
                    result,
                    "CONNECT_EXCEPTION",
                    "RFID reader connection failed: ${e.message ?: "unknown error"}"
                )
            }
        }
    }

    private fun disconnect(result: MethodChannel.Result) {
        executor.execute {
            try {
                stopReadingInternal()
                detachCallbacks()
                safeCloseClient()
                PowerUtil.power("0")
                isConnected.set(false)
                isReading.set(false)
                emitState("disconnected", null)
                postSuccess(result, true)
            } catch (e: Exception) {
                Log.e(TAG, "Exception while disconnecting UHR2 reader", e)
                isConnected.set(false)
                isReading.set(false)
                emitState("disconnected", null)
                postError(result, "DISCONNECT_FAILED", e.message ?: "Disconnect failed")
            }
        }
    }

    private fun startReading(result: MethodChannel.Result) {
        executor.execute {
            if (!isConnected.get()) {
                postError(result, "NOT_CONNECTED", "RFID reader is not connected.")
                return@execute
            }
            if (isReading.get()) {
                postSuccess(result, true)
                return@execute
            }

            try {
                attachCallbacks()
                client.sendUnsynMsg(MsgBaseStop())

                val msg = MsgBaseInventoryEpc().apply {
                    antennaEnable = EnumG.AntennaNo_1
                    inventoryMode = EnumG.InventoryMode_Inventory
                }
                client.sendSynMsg(msg)

                if (msg.rtCode.toInt() == 0) {
                    isReading.set(true)
                    emitState("reading", null)
                    postSuccess(result, true)
                } else {
                    val reason = msg.rtMsg ?: "Failed to start RFID reading (code ${msg.rtCode})."
                    emitState("connected", reason)
                    postError(result, "START_READ_FAILED", reason)
                }
            } catch (e: Exception) {
                Log.e(TAG, "Exception while starting RFID read", e)
                emitState("error", "Failed to start RFID reading.")
                postError(result, "START_READ_EXCEPTION", e.message ?: "Start read failed")
            }
        }
    }

    private fun stopReading(result: MethodChannel.Result) {
        executor.execute {
            try {
                val stopped = stopReadingInternal()
                isReading.set(false)
                if (isConnected.get()) {
                    emitState("connected", null)
                }
                postSuccess(result, stopped)
            } catch (e: Exception) {
                Log.e(TAG, "Exception while stopping RFID read", e)
                isReading.set(false)
                postError(result, "STOP_READ_FAILED", e.message ?: "Stop read failed")
            }
        }
    }

    private fun getPower(result: MethodChannel.Result) {
        executor.execute {
            if (!isConnected.get()) {
                postError(result, "NOT_CONNECTED", "RFID reader is not connected.")
                return@execute
            }
            try {
                val msg = MsgBaseGetPower()
                client.sendSynMsg(msg)
                if (msg.rtCode.toInt() == 0) {
                    val power = msg.dicPower?.get(1) ?: 0
                    postSuccess(result, power)
                } else {
                    postError(result, "GET_POWER_FAILED", msg.rtMsg ?: "Failed to read power.")
                }
            } catch (e: Exception) {
                postError(result, "GET_POWER_EXCEPTION", e.message ?: "Get power failed")
            }
        }
    }

    private fun setPower(powerDbm: Int, result: MethodChannel.Result) {
        executor.execute {
            if (!isConnected.get()) {
                postError(result, "NOT_CONNECTED", "RFID reader is not connected.")
                return@execute
            }
            try {
                val msg = MsgBaseSetPower()
                val table = Hashtable<Int, Int>()
                table[1] = powerDbm
                msg.dicPower = table
                client.sendSynMsg(msg)
                if (msg.rtCode.toInt() == 0) {
                    postSuccess(result, true)
                } else {
                    postError(result, "SET_POWER_FAILED", msg.rtMsg ?: "Failed to set power.")
                }
            } catch (e: Exception) {
                postError(result, "SET_POWER_EXCEPTION", e.message ?: "Set power failed")
            }
        }
    }

    private fun attachCallbacks() {
        client.onTagEpcLog = object : HandlerTagEpcLog {
            override fun log(readerName: String?, info: LogBaseEpcInfo?) {
                if (info == null || info.result != 0) return
                val rawEpc = info.epc ?: return
                if (rawEpc.isBlank()) return

                val payload = mapOf(
                    "epc" to rawEpc,
                    "tid" to (info.tid ?: ""),
                    "rssi" to info.rssi,
                    "antId" to info.antId,
                    "result" to info.result,
                    "timestamp" to System.currentTimeMillis()
                )
                mainHandler.post {
                    tagEventSink?.success(payload)
                }
            }
        }

        client.onTagEpcOver = object : HandlerTagEpcOver {
            override fun log(readerName: String?, info: LogBaseEpcOver?) {
                Log.d(TAG, "onTagEpcOver: ${info?.rtMsg ?: ""}")
            }
        }

        client.onDisconnected = object : HandlerTcpDisconnected {
            override fun log(readerName: String?) {
                Log.w(TAG, "Reader disconnected unexpectedly: $readerName")
                isConnected.set(false)
                isReading.set(false)
                emitState("disconnected", "RFID reader disconnected unexpectedly.")
            }
        }
    }

    private fun detachCallbacks() {
        client.onTagEpcLog = null
        client.onTagEpcOver = null
        client.onDisconnected = null
    }

    private fun stopReadingInternal(): Boolean {
        if (!isConnected.get()) return true
        val stop = MsgBaseStop()
        client.sendSynMsg(stop)
        return stop.rtCode.toInt() == 0
    }

    private fun safeCloseClient() {
        try {
            client.close()
        } catch (e: Exception) {
            Log.w(TAG, "Error closing GClient", e)
        }
    }

    private fun emitState(state: String, message: String?) {
        currentState = state
        mainHandler.post {
            stateEventSink?.success(
                mapOf(
                    "state" to state,
                    "message" to message
                )
            )
        }
    }

    private fun postSuccess(result: MethodChannel.Result, value: Any?) {
        mainHandler.post { result.success(value) }
    }

    private fun postError(result: MethodChannel.Result, code: String, message: String) {
        mainHandler.post { result.error(code, message, null) }
    }

    fun release() {
        methodChannel.setMethodCallHandler(null)
        eventsChannel.setStreamHandler(null)
        stateChannel.setStreamHandler(null)
        triggerChannel.setStreamHandler(null)
        executor.execute {
            try {
                stopReadingInternal()
                detachCallbacks()
                safeCloseClient()
                PowerUtil.power("0")
            } catch (e: Exception) {
                Log.w(TAG, "Error during RFID bridge cleanup", e)
            } finally {
                isConnected.set(false)
                isReading.set(false)
            }
        }
        executor.shutdown()
    }
}
