import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/booking.dart';
import '../widgets/detail_page.dart';
import 'booking_screen.dart';

class BarberDetailScreen extends StatelessWidget {
  const BarberDetailScreen({super.key, required this.barberId});

  final String barberId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final barber = app.barbers.where((b) => b.id == barberId).firstOrNull;
    if (barber == null) return const RemovedPage('Thợ này không còn ở tiệm');
    final done = app.allBookings
        .where((b) =>
            b.barber.id == barberId && b.status == BookingStatus.completed)
        .length;

    return DetailPage(
      title: 'Hồ sơ thợ',
      icon: Icons.person,
      name: barber.name,
      info: [
        ListTile(
          leading: const Icon(Icons.auto_awesome),
          title: const Text('Sở trường'),
          subtitle: Text(barber.specialty),
        ),
        ListTile(
          leading: const Icon(Icons.done_all),
          title: const Text('Lượt cắt đã hoàn thành'),
          trailing: Text('$done'),
        ),
      ],
      reviews: app.reviewsOfBarber(barberId),
      bookLabel: 'Đặt lịch với thợ này',
      bookingScreen: BookingScreen(initialBarber: barber),
    );
  }
}
