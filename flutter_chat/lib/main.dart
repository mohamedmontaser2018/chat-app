import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/api_service.dart';
import 'services/socket_service.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/settings/settings_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // We pass generic dummy options to prevent crash dynamically when google-services.json isn't present
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "dummy-api-key",
        appId: "1:1234567890:android:abcdef",
        messagingSenderId: "1234567890",
        projectId: "dummy-project",
      ),
    );
    FirebaseMessaging.instance.requestPermission();
  } catch (e) {
    debugPrint("Firebase init failed (expected if no valid config): \$e");
  }

  final apiService = ApiService();
  final socketService = SocketService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => ChatProvider(
            apiService: apiService,
            socketService: socketService,
          ),
        ),
      ],
      child: const ChatApp(),
    ),
  );
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, ThemeProvider>(
      builder: (context, auth, themeProvider, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          themeProvider.initializeFromUser(auth.user);
        });

        return MaterialApp(
          title: 'ChatApp',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/home': (context) => const HomeScreen(),
            '/chat': (context) => const ChatScreen(),
            '/profile': (context) => const ProfileScreen(),
            '/settings': (context) => const SettingsScreen(),
          },
        );
      },
    );
  }
}
