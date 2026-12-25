import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/service.dart';
import '../utils/formatters.dart';
import '../widgets/section_title.dart';
import 'booking_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openBooking(BuildContext context, [Service? service]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingScreen(initialService: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final next = app.nextBooking;

    return Scaffold(
      appBar: AppBar(title: const Text('Đặt lịch cắt tóc')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(next == null ? 'Chưa có lịch hẹn' : next.service.name),
              subtitle: next == null
                  ? null
                  : Text('${formatTime(next.start)} ${formatDay(next.start)}, '
                      '${next.barber.name}'),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _openBooking(context),
            icon: const Icon(Icons.content_cut),
            label: const Text('Đặt lịch ngay'),
          ),
          const SectionTitle('Dịch vụ'),
          for (final s in app.services)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.name),
              subtitle: Text('${s.minutes} phút'),
              trailing: Text(formatPrice(s.price)),
              onTap: () => _openBooking(context, s),
            ),
        ],
      ),
    );
  }
}
