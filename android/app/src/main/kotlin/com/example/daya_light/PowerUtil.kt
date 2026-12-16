package com.example.daya_light

import android.util.Log
import java.io.FileWriter

/**
 * Controls UHF module power on the UHR2 handheld via the vendor sysfs node,
 * matching the supplied UHFReaderDemo_LC reference implementation.
 */
object PowerUtil {
    private const val TAG = "Uhr2PowerUtil"
    private const val UHF_POWER_NODE = "/proc/gpiocontrol/set_uhf"

    fun power(state: String): Boolean {
        return try {
            FileWriter(UHF_POWER_NODE).use { writer ->
                writer.write(state)
            }
            Log.d(TAG, "UHF power set to $state at $UHF_POWER_NODE")
            Thread.sleep(300)
            true
        } catch (e: Exception) {
            Log.e(TAG, "Failed to write UHF power state '$state' to $UHF_POWER_NODE", e)
            false
        }
    }
}
