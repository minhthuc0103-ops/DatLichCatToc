import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';

/// Nơi lưu lịch hẹn. Hàm trả về Future để sau này đổi sang
/// Firebase / REST / SQLite mà không phải sửa phần gọi.
abstract class BookingRepository {
  Future<List<Booking>> fetchAll();
  Future<void> add(Booking booking);
  Future<void> update(Booking booking);
}

/// Lưu trên máy bằng shared_preferences (chuỗi JSON).
class LocalBookingRepository implements BookingRepository {
  LocalBookingRepository(this._prefs);

  static const _key = 'bookings';

  final SharedPreferences _prefs;

  @override
  Future<List<Booking>> fetchAll() async => [
        for (final item in jsonDecode(_prefs.getString(_key) ?? '[]') as List)
          Booking.fromJson(item as Map<String, dynamic>),
      ];

  @override
  Future<void> add(Booking booking) async =>
      _save([...await fetchAll(), booking]);

  @override
  Future<void> update(Booking booking) async => _save([
        for (final b in await fetchAll()) b.id == booking.id ? booking : b,
      ]);

  Future<void> _save(List<Booking> list) => _prefs.setString(
      _key, jsonEncode([for (final b in list) b.toJson()]));
}
