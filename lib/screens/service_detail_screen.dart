import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../utils/formatters.dart';
import '../widgets/detail_page.dart';
import 'booking_screen.dart';

class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final service = app.services.where((s) => s.id == serviceId).firstOrNull;
    if (service == null) return const RemovedPage('Dịch vụ này không còn nữa');

    return DetailPage(
      title: 'Chi tiết dịch vụ',
      icon: Icons.content_cut,
      name: service.name,
      info: [
        if (service.description.isNotEmpty)
          Text(service.description, textAlign: TextAlign.center),
        ListTile(
          leading: const Icon(Icons.payments),
          title: const Text('Giá'),
          trailing: Text(formatPrice(service.price)),
        ),
        ListTile(
          leading: const Icon(Icons.schedule),
          title: const Text('Thời lượng'),
          trailing: Text('${service.minutes} phút'),
        ),
      ],
      reviews: app.reviewsOfService(serviceId),
      bookLabel: 'Đặt dịch vụ này',
      bookingScreen: BookingScreen(initialService: service),
    );
  }
}
