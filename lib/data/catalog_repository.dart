import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/barber.dart';
import '../models/service.dart';
import 'sample_data.dart';

/// Nơi lưu danh sách dịch vụ và thợ.
abstract class CatalogRepository {
  Future<List<Service>> fetchServices();
  Future<void> saveServices(List<Service> services);
  Future<List<Barber>> fetchBarbers();
  Future<void> saveBarbers(List<Barber> barbers);
}

/// Lưu trên máy bằng shared_preferences (chuỗi JSON).
class LocalCatalogRepository implements CatalogRepository {
  LocalCatalogRepository(this._prefs);

  static const _servicesKey = 'services';
  static const _barbersKey = 'barbers';

  final SharedPreferences _prefs;

  /// Chỉ dùng dữ liệu mẫu khi chưa từng lưu; chủ tiệm xoá hết thì để trống.
  @override
  Future<List<Service>> fetchServices() async =>
      _read(_servicesKey, Service.fromJson) ?? sampleServices;

  @override
  Future<List<Barber>> fetchBarbers() async =>
      _read(_barbersKey, Barber.fromJson) ?? sampleBarbers;

  @override
  Future<void> saveServices(List<Service> services) => _prefs.setString(
      _servicesKey, jsonEncode([for (final s in services) s.toJson()]));

  @override
  Future<void> saveBarbers(List<Barber> barbers) => _prefs.setString(
      _barbersKey, jsonEncode([for (final b in barbers) b.toJson()]));

  List<T>? _read<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    return [
      for (final item in jsonDecode(raw) as List)
        fromJson(item as Map<String, dynamic>),
    ];
  }
}
