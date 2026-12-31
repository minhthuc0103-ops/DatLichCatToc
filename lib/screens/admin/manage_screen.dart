import 'package:material_ui/material_ui.dart';

import '../schedule_screen.dart';
import 'manage_accounts_screen.dart';
import 'manage_barbers_screen.dart';
import 'manage_services_screen.dart';

/// Tab Quản lý, chỉ hiện với chủ tiệm.
class ManageScreen extends StatelessWidget {
  const ManageScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Quản lý')),
        body: ListView(
          children: [
            _tile(context, Icons.content_cut, 'Quản lý dịch vụ',
                const ManageServicesScreen()),
            _tile(context, Icons.groups, 'Quản lý thợ',
                const ManageBarbersScreen()),
            _tile(context, Icons.calendar_month, 'Lịch làm việc của thợ',
                const ScheduleScreen()),
            _tile(context, Icons.manage_accounts, 'Phân quyền tài khoản',
                const ManageAccountsScreen()),
          ],
        ),
      );

  Widget _tile(
          BuildContext context, IconData icon, String title, Widget screen) =>
      ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen)),
      );
}
