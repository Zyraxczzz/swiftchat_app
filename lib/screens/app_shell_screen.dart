import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swiftchat_app/providers/auth_provider.dart';
import 'package:swiftchat_app/screens/chat_list_screen.dart';
import 'package:swiftchat_app/screens/home_screen.dart';
import 'package:swiftchat_app/screens/profile_screen.dart';
import 'package:swiftchat_app/screens/settings_screen.dart';
import 'package:swiftchat_app/utils/app_theme.dart';

class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key});

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pages = [
      HomeScreen(
        userName: user.name,
        onOpenChats: () => setState(() => _currentIndex = 1),
      ),
      const ChatListScreen(),
      ProfileScreen(
        user: user,
        onLogout: authProvider.signOut,
        showScaffold: false,
      ),
      SettingsScreen(onLogout: authProvider.signOut),
    ];

    return Scaffold(
      body: FuturisticBackground(
        child: SafeArea(
          child: IndexedStack(index: _currentIndex, children: pages),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chat List',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
