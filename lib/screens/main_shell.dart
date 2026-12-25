import 'package:material_ui/material_ui.dart';

import 'appointments_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Khung chính với thanh điều hướng dưới.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [HomeScreen(), AppointmentsScreen(), ProfileScreen()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Trang chủ'),
            NavigationDestination(icon: Icon(Icons.event), label: 'Lịch hẹn'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Tài khoản'),
          ],
        ),
      );
}
