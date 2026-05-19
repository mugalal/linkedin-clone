import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:project/core/services/notifications/models/message_notification_model.dart';

import '../../../auth_service.dart';
import '../../models/remote_message.dart';
import '../../notification_helper.dart';
import '../../notification_storage_helper.dart';
import 'strategy.dart';

class ChatNotificationStrategy extends NotificationStrategy {
  String userName = '';
  @override
  void onTap(Map<String, dynamic> payload) async {
    MessageNotificationModel notificationData =
        MessageNotificationModel.fromMap(payload);
    // if user not in chat screen navigate to chat screen

    if (notificationData.postId != null &&
        notificationData.action_userid != null) {}
  }

  @override
  void onReceive(RemoteMessage message) async {
    print("on tap 1");
    final apiUrl = dotenv.env['API_URL'];
    final token = UserSessionService().token;
    final response = await http.get(
      Uri.parse('$apiUrl/api/profiles'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final profile = data['profile'];
      userName = profile['userName'];
    } else {
      print('Failed to load profile: ${response.body}');
    }
    MessageNotificationModel notificationData =
        MessageNotificationModel.fromMap(message.data);
    // if user not in chat screen show notification
    NotificationHelper().showNotification(
      id: int.tryParse(notificationData.postId!) ?? -1,
      title: userName,
      body: notificationData.content ?? "",
      message: true,
      payload: notificationData.toMap(),
    );
    // store notification in shared preferences to show it in notifications screen
    //await NotificationStorage.addNotification(notificationData);
  }
}
