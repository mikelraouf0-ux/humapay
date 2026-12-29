package com.humapay.humapay

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.humapay.humapay/storage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            val prefs = applicationContext.getSharedPreferences("humapay_prefs", Context.MODE_PRIVATE)
            when (call.method) {
                "getString" -> {
                    val key = call.argument<String>("key")
                    if (key != null) {
                        result.success(prefs.getString(key, null))
                    } else {
                        result.error("INVALID_KEY", "Key is null", null)
                    }
                }
                "setString" -> {
                    val key = call.argument<String>("key")
                    val value = call.argument<String>("value")
                    if (key != null && value != null) {
                        prefs.edit().putString(key, value).apply()
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGS", "Key or value is null", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
