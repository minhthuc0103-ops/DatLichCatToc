import 'package:flutter/services.dart';

import '../models/booking.dart';
import '../utils/formatters.dart';

/// Nhắc lịch bằng thông báo của Android, báo trước giờ hẹn 1 tiếng.
/// Phần đặt báo thức nằm ở Reminders.kt.
class ReminderService {
  const ReminderService();

  static const before = Duration(hours: 1);
  static const channel = MethodChannel('dat_lich_cat_toc/reminders');

  /// [bookings] là toàn bộ lịch cần nhắc; lịch cũ không còn trong đó bị bỏ.
  Future<void> sync(List<Booking> bookings) async {
    try {
      await channel.invokeMethod<void>('sync', [
        for (final b in bookings)
          {
            'id': b.id,
            'at': b.start.subtract(before).millisecondsSinceEpoch,
            'start': b.start.millisecondsSinceEpoch,
            'text': '${b.service.name} với ${b.barber.name} lúc '
                '${formatTime(b.start)} ${formatDay(b.start)}',
          },
      ]);
    } on MissingPluginException {
      // Nền tảng chưa hỗ trợ nhắc lịch (web, Windows, iOS).
    } on PlatformException {
      // Không đặt được báo thức thì vẫn dùng app bình thường.
    }
  }
}
