//notifications_screen.dart
import 'package:flutter/material.dart';
import '../../services/notifications_repository.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifications = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await NotificationsRepository.getAll();
    if (!mounted) return;
    setState(() => _notifications = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await NotificationsRepository.clear();
              _load();
            },
          ),
        ],
      ),
      body: _notifications.isEmpty
          ? const Center(child: Text('No notifications'))
          : ListView.builder(
              itemCount: _notifications.length,
              itemBuilder: (_, i) {
                final n = _notifications[i];
                return ListTile(
                  title: Text(n.title),
                  subtitle: Text(n.message),
                  trailing: Text(
                    '${n.createdAt.hour}:${n.createdAt.minute.toString().padLeft(2, '0')}',
                  ),
                );
              },
            ),
    );
  }
}
