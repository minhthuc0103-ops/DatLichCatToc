import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../utils/formatters.dart';
import '../widgets/catalog_tiles.dart';
import '../widgets/section_title.dart';
import 'barber_list_screen.dart';
import 'booking_screen.dart';
import 'service_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Số dịch vụ và số thợ hiện ở trang chủ, còn lại nằm trong "Xem tất cả".
  static const _preview = 3;

  void _open(BuildContext context, Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final next = app.nextBooking;
    // Thợ được đánh giá cao lên trước.
    final barbers = [...app.barbers]..sort((a, b) => app
        .ratingOfBarber(b.id)
        .average
        .compareTo(app.ratingOfBarber(a.id).average));

    return Scaffold(
      appBar: AppBar(title: const Text('Đặt lịch cắt tóc')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Chào ${app.auth.currentUser?.name ?? 'bạn'}',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(next == null ? 'Chưa có lịch hẹn' : next.service.name),
              subtitle: next == null
                  ? null
                  : Text('${formatTime(next.start)} ${formatDay(next.start)}, '
                      '${next.barber.name}\n${next.statusLabel(app.now())}'),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _open(context, const BookingScreen()),
            icon: const Icon(Icons.content_cut),
            label: const Text('Đặt lịch ngay'),
          ),
          _header(context, 'Dịch vụ', 'Tìm dịch vụ', const ServiceListScreen()),
          for (final s in app.services.take(_preview)) ServiceTile(s),
          _header(context, 'Thợ cắt tóc', 'Tìm thợ', const BarberListScreen()),
          for (final b in barbers.take(_preview)) BarberTile(b),
        ],
      ),
    );
  }

  Widget _header(
          BuildContext context, String title, String search, Widget screen) =>
      Row(
        children: [
          Expanded(child: SectionTitle(title)),
          IconButton(
            tooltip: search,
            icon: const Icon(Icons.search),
            onPressed: () => _open(context, screen),
          ),
          TextButton(
            onPressed: () => _open(context, screen),
            child: const Text('Xem tất cả'),
          ),
        ],
      );
}
