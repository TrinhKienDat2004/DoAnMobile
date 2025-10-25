import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Enable Notifications'),
            value: chatProvider.notificationsEnabled,
            onChanged: chatProvider.toggleNotifications,
            secondary: const Icon(Icons.notifications_active),
          ),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: chatProvider.isDarkMode,
            onChanged: chatProvider.toggleTheme,
            secondary: const Icon(Icons.dark_mode),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('ModernChat v1.0'),
            subtitle: const Text('A modern chat app demo'),
          ),
        ],
      ),
    );
  }
}