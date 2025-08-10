// notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationItem {
  final String title;
  final String message;
  final DateTime receivedAt;

  const NotificationItem({
    required this.title,
    required this.message,
    required this.receivedAt,
  });
}

class NotificationsScreen extends StatelessWidget {
  // Убираем const из конструктора
  NotificationsScreen({Key? key}) : super(key: key);

  // Фиктивные данные уведомлений
  final List<NotificationItem> _notifications = [
    NotificationItem(
      title: "Новое сообщение",
      message: "У вас новое сообщение в чате",
      receivedAt: DateTime(2025, 3, 7, 9, 30),
    ),
    NotificationItem(
      title: "Обновление профиля",
      message: "Ваш профиль успешно обновлён",
      receivedAt: DateTime(2025, 3, 6, 18, 15),
    ),
    NotificationItem(
      title: "Событие дня",
      message: "Не пропустите сегодняшнее событие!",
      receivedAt: DateTime(2025, 3, 5, 12, 0),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Уведомления"),
      ),
      body: ListView.separated(
        itemCount: _notifications.length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          final notification = _notifications[index];
          final formattedDate =
              DateFormat('dd.MM.yyyy HH:mm').format(notification.receivedAt);
          return ListTile(
            leading: const Icon(Icons.notifications),
            title: Text(notification.title),
            subtitle: Text("${notification.message}\n$formattedDate"),
            isThreeLine: true,
          );
        },
      ),
    );
  }
}
