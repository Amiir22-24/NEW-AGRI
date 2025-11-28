import 'package:flutter/material.dart';
import '../models/notification.dart' as notification_model;
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<notification_model.Notification> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await NotificationService.getNotifications(token);

      if (result['success']) {
        setState(() {
          _notifications = result['notifications'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Erreur lors du chargement')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Future<void> _markAsRead(int id) async {
    try {
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await NotificationService.markAsRead(token, id);

      if (result['success']) {
        setState(() {
          final notification = _notifications.firstWhere((n) => n.id == id);
          if (notification != null) {
            // Assuming there's a way to mark as read in the model
          }
        });
      }
    } catch (e) {
      // Handle error silently for mark as read
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? const Center(child: Text('Aucune notification'))
              : ListView.builder(
                  itemCount: _notifications.length,
                  itemBuilder: (context, index) {
                    final notification = _notifications[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: Icon(
                          notification.type == 'alerte' ? Icons.warning :
                          notification.type == 'info' ? Icons.info :
                          Icons.notifications,
                          color: notification.type == 'alerte' ? Colors.red :
                                 notification.type == 'info' ? Colors.blue : Colors.green,
                        ),
                        title: Text(notification.titre),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(notification.message),
                            const SizedBox(height: 4),
                            Text(
                              notification.dateEnvoi.toString().split(' ')[0],
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        trailing: notification.lu == false
                            ? Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                ),
                              )
                            : null,
                        onTap: () {
                          if (notification.lu == false) {
                            _markAsRead(notification.id);
                          }
                          _showNotificationDetails(notification);
                        },
                      ),
                    );
                  },
                ),
    );
  }

  void _showNotificationDetails(notification_model.Notification notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notification.titre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Type: ${notification.type}'),
              const SizedBox(height: 8),
              Text('Message:'),
              Text(notification.message),
              const SizedBox(height: 8),
              Text('Date: ${notification.dateEnvoi.toString().split(' ')[0]}'),
              if (notification.lu == false)
                const Text('Statut: Non lu', style: TextStyle(color: Colors.blue)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}
