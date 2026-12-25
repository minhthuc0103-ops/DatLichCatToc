import 'package:flutter/widgets.dart';

import 'data/booking_repository.dart';
import 'data/sample_data.dart';
import 'models/barber.dart';
import 'models/booking.dart';
import 'models/service.dart';

/// Một khung giờ trên màn đặt lịch.
typedef TimeSlot = ({DateTime start, bool available});

/// Trạng thái chung của app và các quy tắc đặt lịch.
class AppController extends ChangeNotifier {
  /// [now] cho phép test cố định thời gian.
  AppController({required this.repository, DateTime Function()? now})
      : now = now ?? DateTime.now;

  final BookingRepository repository;
  final DateTime Function() now;

  static const openHour = 9;
  static const closeHour = 20;
  static const slotMinutes = 30;

  List<Service> get services => sampleServices;
  List<Barber> get barbers => sampleBarbers;

  List<Booking> _bookings = [];

  /// Lịch hẹn, sắp theo giờ bắt đầu.
  List<Booking> get bookings => List.unmodifiable(_bookings);

  /// Lịch gần nhất sắp tới, null nếu không có.
  Booking? get nextBooking {
    for (final b in _bookings) {
      if (!b.isCancelled && b.start.isAfter(now())) return b;
    }
    return null;
  }

  Future<void> load() async {
    _bookings = await repository.fetchAll()
      ..sort((a, b) => a.start.compareTo(b.start));
    notifyListeners();
  }

  /// Các khung giờ trong [day], kèm việc còn đặt được hay không.
  List<TimeSlot> slotsFor(Service service, Barber barber, DateTime day) => [
        for (var m = openHour * 60; m < closeHour * 60; m += slotMinutes)
          _slot(service, barber, DateTime(day.year, day.month, day.day, 0, m)),
      ];

  TimeSlot _slot(Service service, Barber barber, DateTime start) =>
      (start: start, available: isAvailable(service, barber, start));

  /// Đặt được khi: chưa qua giờ, nằm trong giờ mở cửa, thợ không bận.
  bool isAvailable(Service service, Barber barber, DateTime start) {
    final end = start.add(Duration(minutes: service.minutes));
    final open = DateTime(start.year, start.month, start.day, openHour);
    final close = DateTime(start.year, start.month, start.day, closeHour);
    return start.isAfter(now()) &&
        !start.isBefore(open) &&
        !end.isAfter(close) &&
        !_bookings.any((b) => b.barber.id == barber.id && b.overlaps(start, end));
  }

  /// Trả về false nếu khung giờ không còn đặt được.
  Future<bool> book(Service service, Barber barber, DateTime start) async {
    if (!isAvailable(service, barber, start)) return false;
    await repository.add(Booking(
      id: '${barber.id}-${now().microsecondsSinceEpoch}',
      service: service,
      barber: barber,
      start: start,
    ));
    await load();
    return true;
  }

  Future<void> cancel(Booking booking) async {
    await repository.update(booking.copyWith(status: BookingStatus.cancelled));
    await load();
  }
}

/// Đưa [AppController] xuống cây widget: `AppScope.of(context)`.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
