import 'package:material_ui/material_ui.dart';

import '../auth_controller.dart';
import '../models/account.dart';
import 'admin/manage_screen.dart';
import 'appointments_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';

/// Khung chính với thanh điều hướng dưới. Các tab tuỳ theo quyền.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final isBarber = auth.currentUser?.role == Role.barber;
    final tabs = <(IconData, String, Widget)>[
      (Icons.home, 'Trang chủ', const HomeScreen()),
      (Icons.event, 'Lịch hẹn', const AppointmentsScreen()),
      if (isBarber)
        (Icons.calendar_month, 'Lịch làm việc', const ScheduleScreen()),
      if (auth.isAdmin) (Icons.store, 'Quản lý', const ManageScreen()),
      (Icons.person, 'Tài khoản', const ProfileScreen()),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [for (final (_, _, screen) in tabs) screen],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final (icon, label, _) in tabs)
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
