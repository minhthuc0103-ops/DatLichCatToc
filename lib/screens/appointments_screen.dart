import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/booking.dart';
import '../utils/formatters.dart';
import 'review_screen.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  Future<void> _cancel(BuildContext context, Booking booking) async {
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

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final bookings = app.bookings;

    return Scaffold(
      appBar: AppBar(title: const Text('Lịch hẹn')),
      body: bookings.isEmpty
          ? const Center(child: Text('Bạn chưa đặt lịch nào'))
          : ListView.builder(
              itemCount: bookings.length,
              itemBuilder: (context, i) {
                final b = bookings[i];
                final status = b.statusLabel(app.now());
                final time = '${formatTime(b.start)} ${formatDay(b.start)}';
                final canCancel = app.canCancel(b);
                final canReview = app.canReview(b);
                return ListTile(
                  title: Text('${b.service.name}, ${b.barber.name}'),
                  subtitle: Text(canCancel || canReview ? '$time\n$status' : time),
                  trailing: canCancel
                      ? TextButton(
                          onPressed: () => _cancel(context, b),
                          child: const Text('Huỷ'),
                        )
                      : canReview
                          ? TextButton(
                              onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                      builder: (_) => ReviewScreen(booking: b))),
                              child: const Text('Đánh giá'),
                            )
                          : Text(status),
                );
              },
            ),
    );
  }
}
