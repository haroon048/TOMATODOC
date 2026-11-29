package com.example.frontend

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "tomatodoc/tts_settings",
        ).setMethodCallHandler { call, result ->
            if (call.method == "openTtsSettings") {
                try {
                    startActivity(Intent(Settings.ACTION_TTS_SETTINGS))
                    result.success(true)
                } catch (e: Exception) {
                    result.error("UNAVAILABLE", null, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
