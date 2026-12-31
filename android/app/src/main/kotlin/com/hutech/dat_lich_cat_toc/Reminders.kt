package com.hutech.dat_lich_cat_toc

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build

/**
 * Đặt báo thức nhắc lịch. Dùng báo thức không chính xác tuyệt đối (không cần
 * xin thêm quyền), nên khi máy ngủ có thể trễ vài phút.
 */
object Reminders {
    private const val CHANNEL = "bookings"

    /** Thay toàn bộ lịch nhắc bằng [items]. */
    fun sync(context: Context, items: List<Map<String, Any>>) {
        val pending = prefs(context, "reminders")
        pending.all.keys.forEach { context.alarms().cancel(alarmIntent(context, it)) }
        val editor = pending.edit().clear()
        val now = System.currentTimeMillis()
        for (item in items) {
            val id = item["id"] as String
            val at = (item["at"] as Number).toLong()
            val start = (item["start"] as Number).toLong()
            // Đã nhắc cho đúng giờ hẹn này rồi thì thôi; đổi giờ thì nhắc lại.
            if (start <= now || prefs(context, "reminded").getLong(id, 0) == start) continue
            editor.putString(id, "$at|$start|${item["text"]}")
            setAlarm(context, id, at)
        }
        editor.apply()
    }

    /** Báo thức mất khi khởi động lại máy nên phải đặt lại. */
    fun restore(context: Context) {
        for ((id, value) in prefs(context, "reminders").all) {
            val (at, start) = (value as String).split("|", limit = 3)
            if (start.toLong() > System.currentTimeMillis()) setAlarm(context, id, at.toLong())
        }
    }

    fun show(context: Context, id: String) {
        val value = prefs(context, "reminders").getString(id, null) ?: return
        val (_, start, text) = value.split("|", limit = 3)
        val manager = context.getSystemService(NotificationManager::class.java)
        // Chưa được cấp quyền thì giữ lại để lần đồng bộ sau thử nhắc tiếp.
        if (!manager.areNotificationsEnabled()) return

        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, "Nhắc lịch hẹn", NotificationManager.IMPORTANCE_HIGH)
            )
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val open = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE
        )
        manager.notify(
            id.hashCode(),
            builder
                .setSmallIcon(android.R.drawable.ic_popup_reminder)
                .setContentTitle("Sắp đến giờ cắt tóc")
                .setContentText(text)
                .setStyle(Notification.BigTextStyle().bigText(text))
                .setContentIntent(open)
                .setAutoCancel(true)
                .build()
        )
        prefs(context, "reminded").edit().putLong(id, start.toLong()).apply()
        prefs(context, "reminders").edit().remove(id).apply()
    }

    private fun setAlarm(context: Context, id: String, at: Long) =
        context.alarms().setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarmIntent(context, id))

    private fun alarmIntent(context: Context, id: String): PendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        // data khác nhau thì mỗi lịch là một báo thức riêng
        Intent(context, ReminderReceiver::class.java).setData(Uri.parse("booking:$id")),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )

    private fun Context.alarms() = getSystemService(AlarmManager::class.java)

    private fun prefs(context: Context, name: String): SharedPreferences =
        context.getSharedPreferences(name, Context.MODE_PRIVATE)
}

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Reminders.show(context, intent.data?.schemeSpecificPart ?: return)
    }
}

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) Reminders.restore(context)
    }
}
