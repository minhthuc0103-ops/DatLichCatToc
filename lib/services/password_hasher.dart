import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// Băm mật khẩu bằng PBKDF2-HMAC-SHA256 với salt riêng.
/// Chuỗi lưu có dạng `số vòng:salt:hash`.
class PasswordHasher {
  const PasswordHasher();

  static const _iterations = 30000;

  Future<String> hash(String password) {
    final random = Random.secure();
    final salt = List.generate(16, (_) => random.nextInt(256));
    return _derive(password, salt, _iterations);
  }

  Future<bool> verify(String password, String stored) async {
    final parts = stored.split(':');
    final again =
        await _derive(password, base64Decode(parts[1]), int.parse(parts[0]));
    return again == stored;
  }

  /// Chạy ở isolate riêng để giao diện không bị khựng.
  static Future<String> _derive(
          String password, List<int> salt, int iterations) =>
      Isolate.run(() async {
        final kdf = Pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: iterations,
          bits: 256,
        );
        final key =
            await kdf.deriveKeyFromPassword(password: password, nonce: salt);
        final bytes = await key.extractBytes();
        return '$iterations:${base64Encode(salt)}:${base64Encode(bytes)}';
      });
}
