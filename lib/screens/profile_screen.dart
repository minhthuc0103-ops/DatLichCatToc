import 'package:material_ui/material_ui.dart';

import '../auth_controller.dart';
import '../widgets/form_submit.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with FormSubmit {
  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.currentUser;
    // Vừa đăng xuất: khung hình cuối trước khi về màn đăng nhập.
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(user.name),
            subtitle: Text(user.role.label),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Số điện thoại'),
            subtitle: Text(user.phone),
          ),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email'),
            subtitle: Text(user.email.isEmpty ? 'Chưa có' : user.email),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Sửa hồ sơ'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => EditProfileScreen(account: user))),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.fingerprint),
            title: const Text('Đăng nhập bằng vân tay'),
            subtitle: const Text(
                'Mọi vân tay đã đăng ký trên máy này đều mở được '
                'tài khoản của bạn'),
            value: auth.biometricAccount?.id == user.id,
            onChanged: busy
                ? null
                : (on) => submit(() => auth.setBiometric(on), validate: false),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Đăng xuất'),
            onTap: auth.logout,
          ),
        ],
      ),
    );
  }
}
