package com.example.daya_light

import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var rfidBridge: Uhr2RfidBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        rfidBridge = Uhr2RfidBridge(flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {
        if (keyCode == Uhr2RfidBridge.TRIGGER_KEY_CODE && event?.repeatCount == 0) {
            rfidBridge?.onHardwareTrigger(keyCode)
            return true
        }
        return super.onKeyDown(keyCode, event)
    }

    override fun onDestroy() {
        rfidBridge?.release()
        rfidBridge = null
        super.onDestroy()
    }
}
