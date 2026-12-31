import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../utils/formatters.dart';
import '../widgets/cancel_booking.dart';
import 'appointment_detail_screen.dart';
import 'review_screen.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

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
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) =>
                              AppointmentDetailScreen(bookingId: b.id))),
                  title: Text('${b.service.name}, ${b.barber.name}'),
                  subtitle: Text(canCancel || canReview ? '$time\n$status' : time),
                  trailing: canCancel
                      ? TextButton(
                          onPressed: () => cancelBooking(context, b),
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
