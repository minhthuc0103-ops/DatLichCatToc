import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../utils/formatters.dart';
import '../widgets/cancel_booking.dart';
import 'booking_screen.dart';

/// Chi tiết một lịch hẹn của khách, có nút đổi và huỷ lịch.
class AppointmentDetailScreen extends StatelessWidget {
  const AppointmentDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    // Luôn lấy bản mới nhất để thấy trạng thái sau khi đổi hoặc huỷ.
    final b = app.bookings.where((x) => x.id == bookingId).firstOrNull;
    if (b == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Không tìm thấy lịch hẹn')),
      );
    }

    Widget row(IconData icon, String label, String value) => ListTile(
          leading: Icon(icon),
          title: Text(value),
          subtitle: Text(label),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết lịch hẹn')),
      body: ListView(
        children: [
          row(Icons.content_cut, 'Dịch vụ', b.service.name),
          row(Icons.person, 'Thợ', b.barber.name),
          row(Icons.event, 'Thời gian',
              '${formatTime(b.start)} - ${formatTime(b.end)}, ${formatDate(b.start)}'),
          row(Icons.payments, 'Giá', formatPrice(b.service.price)),
          row(Icons.info_outline, 'Trạng thái', b.statusLabel(app.now())),
        ],
      ),
      bottomNavigationBar: !app.canCancel(b)
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => BookingScreen(editing: b))),
                    child: const Text('Đổi lịch'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => cancelBooking(context, b),
                    child: const Text('Huỷ lịch'),
                  ),
                ],
              ),
            ),
    );
  }
}
