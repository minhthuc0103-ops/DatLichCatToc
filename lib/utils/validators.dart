/// Đưa số điện thoại về dạng 0xxxxxxxxx (bỏ dấu cách, đổi +84 thành 0).
String normalizePhone(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  return digits.length == 11 && digits.startsWith('84')
      ? '0${digits.substring(2)}'
      : digits;
}

String? validateRequired(String? value) =>
    (value ?? '').trim().isEmpty ? 'Không được để trống' : null;

String? validatePhone(String? value) =>
    RegExp(r'^0\d{9}$').hasMatch(normalizePhone(value ?? ''))
        ? null
        : 'Số điện thoại gồm 10 số, bắt đầu bằng 0';

/// Email không bắt buộc, nhưng đã nhập thì phải đúng dạng.
String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return null;
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
      ? null
      : 'Email không đúng';
}

String? validatePassword(String? value) =>
    (value ?? '').trim().length < 6 ? 'Mật khẩu cần ít nhất 6 ký tự' : null;

/// Số nguyên dương, tối đa [max].
String? validatePositiveInt(String? value, {required int max}) {
  final n = int.tryParse((value ?? '').trim());
  return n == null || n <= 0 || n > max ? 'Nhập số từ 1 đến $max' : null;
}
