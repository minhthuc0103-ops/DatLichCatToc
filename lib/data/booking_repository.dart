import '../models/booking.dart';

/// Nơi lưu lịch hẹn. Hàm trả về Future để sau này đổi sang
/// Firebase / REST / SQLite mà không phải sửa phần gọi.
abstract class BookingRepository {
  Future<List<Booking>> fetchAll();
  Future<void> add(Booking booking);
  Future<void> update(Booking booking);
}

/// Bản tạm lưu trong RAM: tắt app là mất dữ liệu.
class InMemoryBookingRepository implements BookingRepository {
  final _items = <String, Booking>{};

  @override
  Future<List<Booking>> fetchAll() async => _items.values.toList();

  @override
  Future<void> add(Booking booking) async => _items[booking.id] = booking;

  @override
  Future<void> update(Booking booking) async => _items[booking.id] = booking;
}
