import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/booking.dart';
import '../utils/formatters.dart';

/// Hỏi lại rồi huỷ lịch, dùng ở danh sách và màn chi tiết.
Future<void> cancelBooking(BuildContext context, Booking booking) async {
  final app = AppScope.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Huỷ lịch hẹn?'),
      content: Text('${booking.service.name}, '
          '${formatTime(booking.start)} ${formatDay(booking.start)}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Giữ lại'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Huỷ lịch'),
        ),
      ],
    ),
  );
  if (yes != true) return;
  try {
    await app.cancel(booking);
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Không huỷ được lịch, thử lại nhé')),
    );
  }
}
