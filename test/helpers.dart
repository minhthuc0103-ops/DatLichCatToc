import 'package:dat_lich_cat_toc/app_controller.dart';
import 'package:dat_lich_cat_toc/auth_controller.dart';
import 'package:dat_lich_cat_toc/data/account_repository.dart';
import 'package:dat_lich_cat_toc/data/booking_repository.dart';
import 'package:dat_lich_cat_toc/data/catalog_repository.dart';
import 'package:dat_lich_cat_toc/data/review_repository.dart';
import 'package:dat_lich_cat_toc/services/biometric_service.dart';
import 'package:dat_lich_cat_toc/services/password_hasher.dart';
import 'package:dat_lich_cat_toc/services/reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Băm giả cho nhanh (isolate không chạy được trong testWidgets).
class FakeHasher implements PasswordHasher {
  const FakeHasher();

  @override
  Future<String> hash(String password) async => 'fake:$password';

  @override
  Future<bool> verify(String password, String stored) async =>
      stored == 'fake:$password';
}

class FakeBiometrics implements BiometricService {
  String? error;

  @override
  Future<String?> enable(String reason) async => error;

  @override
  Future<String?> authenticate(String reason) async => error;
}

/// Đồng hồ chỉnh tay. Mặc định thứ hai 05/01/2026, 10:10.
class FakeClock {
  DateTime time = DateTime(2026, 1, 5, 10, 10);
  DateTime call() => time;
}

/// Mở app trên dữ liệu đang có trong máy; gọi lần nữa = tắt app mở lại.
Future<AppController> openApp({
  FakeBiometrics? biometrics,
  FakeClock? clock,
  ReminderService? reminders,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final now = clock ?? FakeClock();
  final auth = AuthController(
    repository: LocalAccountRepository(prefs),
    biometrics: biometrics ?? FakeBiometrics(),
    hasher: const FakeHasher(),
    now: now.call,
  );
  final app = AppController(
    repository: LocalBookingRepository(prefs),
    catalog: LocalCatalogRepository(prefs),
    reviewRepository: LocalReviewRepository(prefs),
    auth: auth,
    reminders: reminders,
    now: now.call,
  );
  await auth.load();
  await app.load();
  return app;
}

const adminPhone = '0900000001';
const customerPhone = '0900000002';
const testPassword = 'matkhau';

/// Đăng ký rồi đăng nhập luôn. Người đầu tiên là chủ tiệm.
Future<String?> signUp(AppController app, String phone, {String? name}) =>
    app.auth.register(
      name: name ?? 'Người $phone',
      phone: phone,
      email: '',
      password: testPassword,
      securityQuestion: 'Món ăn?',
      answer: 'Phở',
    );

void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(411, 914);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
