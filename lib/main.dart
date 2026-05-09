import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swiftchat_app/firebase_options.dart';
import 'package:swiftchat_app/providers/auth_provider.dart';
import 'package:swiftchat_app/screens/app_shell_screen.dart';
import 'package:swiftchat_app/screens/auth_screen.dart';
import 'package:swiftchat_app/screens/splash_screen.dart';
import 'package:swiftchat_app/utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SwiftChatApp());
}

class SwiftChatApp extends StatelessWidget {
  const SwiftChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SwiftChat',
        theme: buildAppTheme(),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const SplashScreen();
        }
        if (authProvider.currentUser == null) {
          return const AuthScreen();
        }
        return const AppShellScreen();
      },
    );
  }
}
