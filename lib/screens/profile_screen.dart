import 'package:material_ui/material_ui.dart';

/// Chỗ trống cho phần đăng nhập và thông tin khách, làm ở bước sau.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tài khoản')),
        body: const Center(child: Text('Chưa đăng nhập')),
      );
}
