import 'dart:convert';
import 'dart:developer' as dev;

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:project/core/services/connection_api.dart';

import '../auth_service.dart';
import 'notification_strategy/notifier.dart';

class NotificationController {
  /// Use this method to detect when a new notification or a schedule is created
  @pragma("vm:entry-point")
  static Future<void> onNotificationCreatedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    // Your code goes here
  }

  /// Use this method to detect every time that a new notification is displayed
  @pragma("vm:entry-point")
  static Future<void> onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    // Your code goes here
  }

  /// Use this method to detect if the user dismissed a notification
  @pragma("vm:entry-point")
  static Future<void> onDismissActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    // Your code goes here
  }

  /// Use this method to detect when the user taps on a notification or action button
  // @pragma("vm:entry-point")
  // static Future<void> onActionReceivedMethod(
  //   ReceivedAction receivedAction,
  // ) async {
  //   Notifier().onTap(receivedAction.payload);
  // }

  static Future<String?> getUserNameById(String id) async {
    final apiUrl = dotenv.env['API_URL'];
    final token = await UserSessionService().token;

    try {
      final response = await http.get(
        Uri.parse('$apiUrl/api/profiles/me/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final profile = data['profile'];
        print('profile ${profile['userName']}');
        return profile['userName'] as String?;
      } else {
        print(
          'Failed to load profile: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Error fetching user name: $e');
      return null;
    }
  }

  @pragma("vm:entry-point")
  static Future<void> onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    final payload = receivedAction.payload;
    if (payload == null || payload['type'] != 'connection_request') return;

    final requestId = payload['requestId'];
    if (requestId == null) return;

    // Navigate to NotificationsPage (if not handling action directly)
    //     void handleReceivedAction(ReceivedAction receivedAction, BuildContext context) {
    //   if (receivedAction.buttonKeyPressed.isEmpty) {
    //     Navigator.of(context).push(
    //       MaterialPageRoute(
    //         builder: (context) => const NotificationsScreen(),
    //       ),
    //     );
    //     return;
    //   }
    // }

    try {
      final connectionApiService = ConnectionApiService(http.Client());
      if (receivedAction.buttonKeyPressed == 'ACCEPT') {
        await connectionApiService.acceptRequest(requestId);
        await AwesomeNotifications().createNotification(
          content: NotificationContent(
            id: DateTime.now().millisecondsSinceEpoch % 10000,
            channelKey: 'connection_requests',
            title: 'Connection Accepted',
            body: 'You have accepted the connection request.',
          ),
        );
      } else if (receivedAction.buttonKeyPressed == 'DECLINE') {
        await connectionApiService.declineRequest(requestId);
        await AwesomeNotifications().createNotification(
          content: NotificationContent(
            id: DateTime.now().millisecondsSinceEpoch % 10000,
            channelKey: 'connection_requests',
            title: 'Connection Declined',
            body: 'You have declined the connection request.',
          ),
        );
      }
    } catch (e) {
      dev.log(
        'Error handling notification action: $e',
        name: 'NotificationController',
      );
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecondsSinceEpoch % 10000,
          channelKey: 'connection_requests',
          title: 'Action Failed',
          body: 'Failed to process your request: $e',
        ),
      );
    }
  }
}
