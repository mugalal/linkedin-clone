import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:project/core/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:project/core/services/notifications/models/message_notification_model.dart';

class NotificationStorage {
  static const _key = 'stored_notifications';

  static Future<List<MessageNotificationModel>> getNotifications() async {
    final apiUrl = dotenv.env['API_URL'];
    final token = await UserSessionService().token;

    final response = await http.get(
      Uri.parse('$apiUrl/api/notifications/me'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return data
          .map<MessageNotificationModel>(
            (json) => MessageNotificationModel.fromMap(json),
          )
          .toList();
    } else {
      print('Failed to load notifications: ${response.body}');
      return [];
    }
  }

  static Future<void> saveNotifications(
    List<MessageNotificationModel> notifications,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = notifications.map((n) => jsonEncode(n.toMap())).toList();
    await prefs.setStringList(_key, encoded);
  }

  static Future<void> markAllAsRead() async {
    final notifications = await getNotifications();
    final apiUrl = dotenv.env['API_URL'];
    final token = await UserSessionService().token;

    for (final notification in notifications) {
      if (!notification.is_read) {
        final uri = Uri.parse(
          '$apiUrl/api/notifications/me/${notification.id}/markasread',
        );
        final response = await http.patch(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        if (response.statusCode != 200) {
          print(
            'Failed to mark notification ${notification.id} as read: ${response.statusCode} ${response.body}',
          );
        }
      }
    }
  }
}
