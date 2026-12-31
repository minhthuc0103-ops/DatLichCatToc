import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/barber.dart';
import '../models/service.dart';
import '../screens/barber_detail_screen.dart';
import '../screens/service_detail_screen.dart';
import '../utils/formatters.dart';
import 'rating_view.dart';

/// Một dòng dịch vụ, bấm vào để xem chi tiết.
class ServiceTile extends StatelessWidget {
  const ServiceTile(this.service, {super.key});

  final Service service;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.content_cut)),
          title: Text(service.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${service.minutes} phút'),
              RatingLabel(AppScope.of(context).ratingOfService(service.id)),
            ],
          ),
          trailing: Text(formatPrice(service.price)),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => ServiceDetailScreen(serviceId: service.id))),
        ),
      );
}

/// Một dòng thợ, bấm vào để xem hồ sơ.
class BarberTile extends StatelessWidget {
  const BarberTile(this.barber, {super.key});

  final Barber barber;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(barber.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(barber.specialty),
              RatingLabel(AppScope.of(context).ratingOfBarber(barber.id)),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => BarberDetailScreen(barberId: barber.id))),
        ),
      );
}
