package com.example.frontend

import android.content.Intent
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
                    val ttsIntent = Intent("android.settings.TTS_SETTINGS")
                    if (ttsIntent.resolveActivity(packageManager) != null) {
                        startActivity(ttsIntent)
                        result.success(true)
                    } else {
                        val googleTtsIntent =
                            packageManager.getLaunchIntentForPackage(
                                "com.google.android.tts",
                            )
                        if (googleTtsIntent != null) {
                            startActivity(googleTtsIntent)
                            result.success(true)
                        } else {
                            result.error("UNAVAILABLE", null, null)
                        }
                    }
                } catch (e: Exception) {
                    result.error("UNAVAILABLE", null, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
