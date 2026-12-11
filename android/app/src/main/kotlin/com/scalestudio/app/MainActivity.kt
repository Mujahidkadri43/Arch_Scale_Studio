package com.scalestudio.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.scalestudio.app/ar_bridge"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val detector = DeviceCapabilityDetector(this)
        val arBridge = ArCoreMeasurementBridge(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "detectCapabilities" -> result.success(detector.detect())
                    "startArSession" -> result.success(arBridge.checkAndPrepareSession())
                    else -> result.notImplemented()
                }
            }
    }
}
