import 'package:flutter/material.dart';
import '../startup/my_postings_screen.dart';
import 'profile_screen.dart';

class StartupNavShell extends StatefulWidget {
  const StartupNavShell({super.key});

  @override
  State<StartupNavShell> createState() => _StartupNavShellState();
}

class _StartupNavShellState extends State<StartupNavShell> {
  int _index = 0;

  final _screens = const [
    MyPostingsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Postings'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
