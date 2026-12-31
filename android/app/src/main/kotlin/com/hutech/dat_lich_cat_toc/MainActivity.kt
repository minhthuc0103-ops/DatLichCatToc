package com.hutech.dat_lich_cat_toc

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// biometric_storage cần FragmentActivity để hiện hộp thoại vân tay
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dat_lich_cat_toc/reminders")
            .setMethodCallHandler { call, result ->
                if (call.method != "sync") return@setMethodCallHandler result.notImplemented()
                val items = call.arguments<List<Map<String, Any>>>().orEmpty()
                if (items.isNotEmpty()) askNotificationPermission()
                Reminders.sync(applicationContext, items)
                result.success(null)
            }
    }

    // Vừa được cấp quyền: đặt lại báo thức để lịch sát giờ không bị lỡ lời nhắc.
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 1001 && grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            Reminders.restore(applicationContext)
        }
    }

    private var asked = false

    private fun askNotificationPermission() {
        if (asked || Build.VERSION.SDK_INT < 33) return
        asked = true
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
        }
    }
}
