package com.scalestudio.app

import android.content.Context
import com.google.ar.core.ArCoreApk
import com.google.ar.core.Config
import com.google.ar.core.Session
import kotlin.math.sqrt

class ArCoreMeasurementBridge(private val context: Context) {
    fun checkAndPrepareSession(): Map<String, Any> {
        val availability = ArCoreApk.getInstance().checkAvailability(context)
        if (!availability.isSupported) {
            return mapOf(
                "status" to "unsupported",
                "reason" to "ARCore is not supported on this Android device. Use Photo Calibration Fallback."
            )
        }
        return try {
            val session = Session(context)
            val depthSupported = session.isDepthModeSupported(Config.DepthMode.AUTOMATIC)
            val config = Config(session).apply {
                depthMode = if (depthSupported) Config.DepthMode.AUTOMATIC else Config.DepthMode.DISABLED
                planeFindingMode = Config.PlaneFindingMode.HORIZONTAL_AND_VERTICAL
            }
            session.configure(config)
            session.close()
            mapOf(
                "status" to "ready",
                "depthEnabled" to depthSupported,
                "trackingMode" to if (depthSupported) "ARCore Depth API" else "ARCore Camera Tracking"
            )
        } catch (e: Exception) {
            mapOf("status" to "error", "reason" to (e.message ?: "Unable to initialize ARCore session"))
        }
    }

    fun distanceBetweenMeters(p1: FloatArray, p2: FloatArray): Double {
        val dx = (p2[0] - p1[0]).toDouble()
        val dy = (p2[1] - p1[1]).toDouble()
        val dz = (p2[2] - p1[2]).toDouble()
        return sqrt(dx * dx + dy * dy + dz * dz)
    }
}
