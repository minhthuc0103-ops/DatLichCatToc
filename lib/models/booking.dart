import 'barber.dart';
import 'service.dart';

enum BookingStatus { confirmed, cancelled }

/// Một lịch hẹn của khách.
class Booking {
  const Booking({
    required this.id,
    required this.service,
    required this.barber,
    required this.start,
    this.status = BookingStatus.confirmed,
  });

  final String id;
  final Service service;
  final Barber barber;
  final DateTime start;
  final BookingStatus status;

  DateTime get end => start.add(Duration(minutes: service.minutes));

  bool get isCancelled => status == BookingStatus.cancelled;

  /// Khoảng [from]–[to] có đè lên lịch này không (lịch đã huỷ thì bỏ qua).
  bool overlaps(DateTime from, DateTime to) =>
      !isCancelled && from.isBefore(end) && start.isBefore(to);

  Booking copyWith({BookingStatus? status}) => Booking(
        id: id,
        service: service,
        barber: barber,
        start: start,
        status: status ?? this.status,
      );
}
