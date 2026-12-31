import 'package:biometric_storage/biometric_storage.dart';
import 'package:flutter/services.dart';

/// Quét vân tay đã đăng ký trên máy.
///
/// Dùng biometric_storage vì gói này chỉ nhận sinh trắc học loại mạnh
/// (BIOMETRIC_STRONG): khuôn mặt 2D của đa số máy Android không dùng được.
/// Lúc bật thì ghi một dấu được khoá bằng vân tay, lúc đăng nhập thì đọc lại.
class BiometricService {
  /// Khoá cũ đã bị huỷ (máy vừa thêm vân tay mới), phải bật lại từ đầu.
  static const keyLost = 'Vân tay trên máy đã thay đổi. '
      'Hãy đăng nhập bằng mật khẩu rồi bật lại';

  static const _marker = 'on';

  Future<BiometricStorageFile> _file(String reason) =>
      BiometricStorage().getStorage(
        'fingerprint_login',
        options: StorageFileInitOptions(
          authenticationValidityDurationSeconds: -1,
          androidBiometricOnly: true,
        ),
        promptInfo: PromptInfo(
          androidPromptInfo: AndroidPromptInfo(
            title: 'Quét vân tay',
            subtitle: reason,
            negativeButton: 'Huỷ',
            confirmationRequired: false,
          ),
        ),
      );

  /// Bật đăng nhập bằng vân tay. Trả về null nếu thành công, ngược lại là
  /// câu lỗi.
  Future<String?> enable(String reason) => _guard(() async {
        await (await _file(reason)).write(_marker);
        return null;
      });

  /// Trả về null nếu quét đúng, ngược lại là câu lỗi.
  Future<String?> authenticate(String reason) => _guard(() async {
        final value = await (await _file(reason)).read();
        return value == _marker ? null : keyLost;
      });

  Future<String?> _guard(Future<String?> Function() action) async {
    try {
      return await action();
    } on AuthException catch (e) {
      return switch (e.code) {
        AuthExceptionCode.userCanceled ||
        AuthExceptionCode.canceled =>
          'Đã huỷ quét',
        AuthExceptionCode.timeout => 'Hết thời gian quét, thử lại nhé',
        // Gồm cả trường hợp quét sai quá nhiều lần nên cảm biến bị khoá.
        _ => 'Không quét được, thử lại sau hoặc dùng mật khẩu',
      };
    } on PlatformException catch (e) {
      // Android từ chối tạo khoá khi máy chưa có vân tay hoặc mã khoá màn hình.
      final text = '${e.code} ${e.message}';
      return text.contains('enrolled') || text.contains('lock screen')
          ? 'Máy chưa đăng ký vân tay'
          : 'Không dùng được vân tay trên máy này';
    }
  }
}
