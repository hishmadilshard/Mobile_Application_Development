import 'package:flutter/material.dart';
import '../widgets/custom_icon.dart';
import '../widgets/custom_buttons.dart';
import 'dashboard_screen.dart';
import 'records_screen.dart';
import 'profile_screen.dart';
import 'add_record_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const RecordsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: CustomIcon(icon: CustomIcons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: CustomIcon(icon: CustomIcons.records),
            label: 'Records',
          ),
          BottomNavigationBarItem(
            icon: CustomIcon(icon: CustomIcons.profile),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 1 
          ? CustomButtons.floatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddRecordScreen(),
                  ),
                );
              },
            )
          : null,
    );
  }
}