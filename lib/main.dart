import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_controller.dart';
import 'auth_controller.dart';
import 'data/account_repository.dart';
import 'data/booking_repository.dart';
import 'data/catalog_repository.dart';
import 'data/review_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/main_shell.dart';
import 'services/biometric_service.dart';
import 'services/reminder_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Sau này đổi nơi lưu dữ liệu thì chỉ cần thay các repository ở đây.
  final auth = AuthController(
    repository: LocalAccountRepository(prefs),
    biometrics: BiometricService(),
  );
  final app = AppController(
    repository: LocalBookingRepository(prefs),
    catalog: LocalCatalogRepository(prefs),
    reviewRepository: LocalReviewRepository(prefs),
    auth: auth,
    reminders: const ReminderService(),
  );
  await auth.load();
  await app.load();
  runApp(BarberApp(controller: app));
}

class BarberApp extends StatelessWidget {
  const BarberApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) => AuthScope(
        controller: controller.auth,
        child: AppScope(
          controller: controller,
          child: MaterialApp(
            title: 'Đặt lịch cắt tóc',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: const _AuthGate(),
          ),
        ),
      );
}

/// Chưa đăng nhập thì vào màn đăng nhập (hoặc tạo tài khoản chủ tiệm).
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.currentUser;
    if (user != null) return MainShell(key: ValueKey(user.id));
    return auth.needsSetup ? const RegisterScreen() : const LoginScreen();
  }
}
