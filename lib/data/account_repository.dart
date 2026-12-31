import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';

/// Nơi lưu tài khoản và lựa chọn đăng nhập bằng vân tay.
abstract class AccountRepository {
  Future<List<Account>> fetchAll();
  Future<void> saveAll(List<Account> accounts);

  /// Tài khoản được mở bằng vân tay trên máy này.
  Future<String?> fetchBiometricAccountId();
  Future<void> saveBiometricAccountId(String? id);
}

/// Lưu trên máy bằng shared_preferences (chuỗi JSON).
class LocalAccountRepository implements AccountRepository {
  LocalAccountRepository(this._prefs);

  static const _accountsKey = 'accounts';
  static const _biometricKey = 'biometric_account_id';

  final SharedPreferences _prefs;

  @override
  Future<List<Account>> fetchAll() async => [
        for (final item
            in jsonDecode(_prefs.getString(_accountsKey) ?? '[]') as List)
          Account.fromJson(item as Map<String, dynamic>),
      ];

  @override
  Future<void> saveAll(List<Account> accounts) => _prefs.setString(
      _accountsKey, jsonEncode([for (final a in accounts) a.toJson()]));

  @override
  Future<String?> fetchBiometricAccountId() async =>
      _prefs.getString(_biometricKey);

  @override
  Future<void> saveBiometricAccountId(String? id) => id == null
      ? _prefs.remove(_biometricKey)
      : _prefs.setString(_biometricKey, id);
}
