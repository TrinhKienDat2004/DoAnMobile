import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/settings_screen.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _fadeRoute(const HomeScreen());
      case '/chat':
        final args = settings.arguments as Map<String, dynamic>;
        return _slideRoute(ChatScreen(
          chatId: args['chatId'],
          chatName: args['chatName'],
          isGroup: args['isGroup'] ?? false,
        ));
      case '/settings':
        return _fadeRoute(const SettingsScreen());
      default:
        return _fadeRoute(const HomeScreen());
    }
  }

  static PageRouteBuilder _fadeRoute(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      );

  static PageRouteBuilder _slideRoute(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.ease)),
          child: child,
        ),
      );
}