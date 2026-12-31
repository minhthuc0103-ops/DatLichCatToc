import 'package:flutter/widgets.dart';

import 'data/account_repository.dart';
import 'models/account.dart';
import 'services/biometric_service.dart';
import 'services/password_hasher.dart';
import 'utils/new_id.dart';
import 'utils/validators.dart';

/// Tài khoản, đăng nhập và phân quyền.
/// Các hàm trả về String?: null là thành công, ngược lại là câu lỗi để hiện.
class AuthController extends ChangeNotifier {
  AuthController({
    required this.repository,
    required this.biometrics,
    this.hasher = const PasswordHasher(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final AccountRepository repository;
  final BiometricService biometrics;
  final PasswordHasher hasher;
  final DateTime Function() _now;

  static const maxAttempts = 5;
  static const lockDuration = Duration(seconds: 30);

  List<Account> _accounts = [];
  String? _userId;
  String? _biometricId;

  /// Số lần nhập sai liên tiếp theo số điện thoại (mất khi tắt app).
  final _failures = <String, ({int count, DateTime last})>{};

  List<Account> get accounts => List.unmodifiable(_accounts);
  Account? get currentUser => _byId(_userId);
  bool get isAdmin => currentUser?.role == Role.admin;

  /// Máy chưa có tài khoản nào: người đăng ký đầu tiên là chủ tiệm.
  bool get needsSetup => _accounts.isEmpty;

  /// Tài khoản đã bật đăng nhập bằng sinh trắc học trên máy này.
  Account? get biometricAccount => _byId(_biometricId);

  Account? _byId(String? id) => _accounts.where((a) => a.id == id).firstOrNull;
  Account? _byPhone(String phone) =>
      _accounts.where((a) => a.phone == normalizePhone(phone)).firstOrNull;

  Future<void> load() async {
    _accounts = await repository.fetchAll();
    _biometricId = await repository.fetchBiometricAccountId();
    notifyListeners();
  }

  /// Chặn ở tầng nghiệp vụ, không chỉ dựa vào việc ẩn nút.
  void requireAdmin() {
    if (!isAdmin) throw StateError('Chỉ chủ tiệm được dùng chức năng này');
  }

  Future<String?> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String securityQuestion,
    required String answer,
  }) async {
    if (_byPhone(phone) != null) return 'Số điện thoại này đã có tài khoản';
    final account = Account(
      id: newId(),
      name: name.trim(),
      phone: normalizePhone(phone),
      email: email.trim(),
      role: needsSetup ? Role.admin : Role.customer,
      passwordHash: await hasher.hash(password),
      securityQuestion: securityQuestion,
      answerHash: await hasher.hash(_cleanAnswer(answer)),
    );
    await _saveAll([..._accounts, account]);
    _userId = account.id;
    notifyListeners();
    return null;
  }

  Future<String?> login(String phone, String password) async {
    final locked = _lockMessage(phone);
    if (locked != null) return locked;
    final account = _byPhone(phone);
    if (account == null ||
        !await hasher.verify(password, account.passwordHash)) {
      _recordFailure(phone);
      return 'Sai số điện thoại hoặc mật khẩu';
    }
    _failures.remove(normalizePhone(phone));
    _userId = account.id;
    notifyListeners();
    return null;
  }

  Future<String?> loginWithBiometric() async {
    final account = biometricAccount;
    if (account == null) return 'Chưa bật đăng nhập bằng vân tay';
    final error = await biometrics.authenticate('Đăng nhập ${account.name}');
    if (error == BiometricService.keyLost) await _setBiometricId(null);
    if (error != null) return error;
    _userId = account.id;
    notifyListeners();
    return null;
  }

  void logout() {
    _userId = null;
    notifyListeners();
  }

  /// Bật/tắt cho tài khoản đang đăng nhập. Mỗi máy chỉ gắn một tài khoản.
  Future<String?> setBiometric(bool enabled) async {
    final user = currentUser!;
    if (enabled) {
      final error = await biometrics.enable('Bật cho ${user.name}');
      if (error != null) return error;
    }
    await _setBiometricId(enabled ? user.id : null);
    return null;
  }

  /// Câu hỏi bảo mật của số điện thoại, null nếu không có tài khoản.
  String? securityQuestionOf(String phone) => _byPhone(phone)?.securityQuestion;

  Future<String?> resetPassword({
    required String phone,
    required String answer,
    required String newPassword,
  }) async {
    final locked = _lockMessage(phone);
    if (locked != null) return locked;
    final account = _byPhone(phone);
    if (account == null ||
        !await hasher.verify(_cleanAnswer(answer), account.answerHash)) {
      _recordFailure(phone);
      return 'Câu trả lời chưa đúng';
    }
    await _replace(
        account.copyWith(passwordHash: await hasher.hash(newPassword)));
    _failures.remove(account.phone);
    // Đặt lại mật khẩu thì phải bật lại sinh trắc học cho chắc.
    if (_biometricId == account.id) await _setBiometricId(null);
    return null;
  }

  Future<String?> updateProfile({
    required String name,
    required String phone,
    required String email,
  }) async {
    final user = currentUser!;
    final owner = _byPhone(phone);
    if (owner != null && owner.id != user.id) {
      return 'Số điện thoại này đã có tài khoản';
    }
    await _replace(user.copyWith(
      name: name.trim(),
      phone: normalizePhone(phone),
      email: email.trim(),
    ));
    return null;
  }

  /// Chủ tiệm đổi quyền tài khoản khác. Không tự đổi quyền của mình được,
  /// nhờ vậy luôn còn ít nhất một chủ tiệm.
  Future<String?> setRole(Account account, Role role, {String? barberId}) async {
    requireAdmin();
    if (account.id == _userId) return 'Không thể tự đổi quyền của mình';
    if (role == Role.barber) {
      if (barberId == null) return 'Hãy chọn hồ sơ thợ';
      if (_accounts.any((a) => a.id != account.id && a.barberId == barberId)) {
        return 'Thợ này đã gắn với tài khoản khác';
      }
    }
    await _replace(account.withRole(
      role,
      barberId: role == Role.barber ? barberId : null,
    ));
    return null;
  }

  static String _cleanAnswer(String answer) => answer.trim().toLowerCase();

  String? _lockMessage(String phone) {
    final f = _failures[normalizePhone(phone)];
    if (f == null || f.count < maxAttempts) return null;
    if (_now().isBefore(f.last.add(lockDuration))) {
      return 'Nhập sai quá nhiều lần, đợi ${lockDuration.inSeconds} giây nhé';
    }
    _failures.remove(normalizePhone(phone));
    return null;
  }

  void _recordFailure(String phone) {
    final key = normalizePhone(phone);
    _failures[key] = (count: (_failures[key]?.count ?? 0) + 1, last: _now());
  }

  Future<void> _replace(Account account) => _saveAll(
      [for (final a in _accounts) a.id == account.id ? account : a]);

  Future<void> _saveAll(List<Account> list) async {
    await repository.saveAll(list);
    _accounts = list;
    notifyListeners();
  }

  Future<void> _setBiometricId(String? id) async {
    await repository.saveBiometricAccountId(id);
    _biometricId = id;
    notifyListeners();
  }
}

/// Đưa [AuthController] xuống cây widget: `AuthScope.of(context)`.
class AuthScope extends InheritedNotifier<AuthController> {
  const AuthScope({
    super.key,
    required AuthController controller,
    required super.child,
  }) : super(notifier: controller);

  static AuthController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthScope>()!.notifier!;
}
