import 'barber.dart';
import 'service.dart';

enum BookingStatus {
  pending('Chờ xác nhận'),
  confirmed('Đã xác nhận'),
  completed('Hoàn thành'),
  rejected('Bị từ chối'),
  cancelled('Đã huỷ');

  const BookingStatus(this.label);
  final String label;
}

/// Một lịch hẹn của khách.
class Booking {
  const Booking({
    required this.id,
    required this.customerId,
    required this.service,
    required this.barber,
    required this.start,
    this.status = BookingStatus.pending,
  });

  final String id;

  /// Id tài khoản của khách đặt lịch.
  final String customerId;
  final Service service;
  final Barber barber;
  final DateTime start;
  final BookingStatus status;

  DateTime get end => start.add(Duration(minutes: service.minutes));

  /// Còn chờ thợ xác nhận hoặc chờ cắt.
  bool get isActive =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  /// Lịch đã huỷ hoặc bị từ chối thì trả lại khung giờ cho khách khác.
  bool get _freesSlot =>
      status == BookingStatus.cancelled || status == BookingStatus.rejected;

  /// Khoảng [from]–[to] có đè lên lịch này không.
  bool overlaps(DateTime from, DateTime to) =>
      !_freesSlot && from.isBefore(end) && start.isBefore(to);

  /// Hết giờ hẹn mà thợ vẫn chưa xác nhận.
  bool isExpired(DateTime now) =>
      status == BookingStatus.pending && !end.isAfter(now);

  String statusLabel(DateTime now) =>
      isExpired(now) ? 'Quá hạn' : status.label;

  Booking copyWith({
    Service? service,
    Barber? barber,
    DateTime? start,
    BookingStatus? status,
  }) =>
      Booking(
        id: id,
        customerId: customerId,
        service: service ?? this.service,
        barber: barber ?? this.barber,
        start: start ?? this.start,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerId': customerId,
        'service': service.toJson(),
        'barber': barber.toJson(),
        'start': start.toIso8601String(),
        'status': status.name,
      };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        customerId: json['customerId'] as String,
        service: Service.fromJson(json['service'] as Map<String, dynamic>),
        barber: Barber.fromJson(json['barber'] as Map<String, dynamic>),
        start: DateTime.parse(json['start'] as String),
        status: BookingStatus.values.byName(json['status'] as String),
      );
}
