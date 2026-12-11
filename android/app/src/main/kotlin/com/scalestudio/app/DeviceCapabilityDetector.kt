package com.scalestudio.app

import android.content.Context
import com.google.ar.core.ArCoreApk
import com.google.ar.core.Config
import com.google.ar.core.Session

class DeviceCapabilityDetector(private val context: Context) {
    fun detect(): Map<String, Any> {
        val availability = ArCoreApk.getInstance().checkAvailability(context)
        val arSupported = availability.isSupported
        var hasDepth = false

        if (arSupported) {
            try {
                val session = Session(context)
                hasDepth = session.isDepthModeSupported(Config.DepthMode.AUTOMATIC)
                session.close()
            } catch (_: Exception) {
                hasDepth = false
            }
        }

        return mapOf(
            "platform" to "android",
            "arSupported" to arSupported,
            "hasLidar" to false,
            "hasArDepth" to hasDepth,
            "hasRoomPlan" to false
        )
    }
}
