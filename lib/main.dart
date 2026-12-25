import 'package:material_ui/material_ui.dart';

import 'app_controller.dart';
import 'data/booking_repository.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

void main() {
  // Sau này đổi nơi lưu dữ liệu thì chỉ cần thay repository ở đây,
  // và gọi controller.load() để nạp lịch đã lưu.
  runApp(BarberApp(
    controller: AppController(repository: InMemoryBookingRepository()),
  ));
}

class BarberApp extends StatelessWidget {
  const BarberApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) => AppScope(
        controller: controller,
        child: MaterialApp(
          title: 'Đặt lịch cắt tóc',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          home: const MainShell(),
        ),
      );
}
