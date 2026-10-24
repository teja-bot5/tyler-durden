package io.github.tejabot5.tyler

import android.os.Build
import android.view.HapticFeedbackConstants
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tyler/haptics")
            .setMethodCallHandler { call, result ->
                if (call.method != "perform") return@setMethodCallHandler result.notImplemented()
                val constant = when (call.arguments as? String) {
                    "confirm" -> if (Build.VERSION.SDK_INT >= 30) {
                        HapticFeedbackConstants.CONFIRM
                    } else {
                        HapticFeedbackConstants.VIRTUAL_KEY
                    }
                    "reject" -> if (Build.VERSION.SDK_INT >= 30) {
                        HapticFeedbackConstants.REJECT
                    } else {
                        HapticFeedbackConstants.LONG_PRESS
                    }
                    "clockTick" -> HapticFeedbackConstants.CLOCK_TICK
                    "longPress" -> HapticFeedbackConstants.LONG_PRESS
                    else -> null
                }
                if (constant == null) {
                    result.success(false)
                } else {
                    result.success(window.decorView.performHapticFeedback(constant))
                }
            }
    }
}
