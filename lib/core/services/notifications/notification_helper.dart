import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:project/core/services/notifications/models/message_notification_model.dart';

import 'notification_storage_helper.dart';

class NotificationHelper {
  static final NotificationHelper instance = NotificationHelper._();

  NotificationHelper._() {
    if (awesomeNotifications == null) {
      init();
    }
  }

  factory NotificationHelper() => instance;
  AwesomeNotifications? awesomeNotifications;

  Future<void> init() async {
    if (awesomeNotifications == null) {
      awesomeNotifications = AwesomeNotifications();
      await awesomeNotifications?.initialize(
        // set the icon to null if you want to use the default app icon
        null,
        [
          NotificationChannel(
            channelGroupKey: 'app_channel_group',
            importance: NotificationImportance.Max,
            channelKey: 'app_channel',
            channelName: 'Linkedin',
            channelDescription: 'Linkedin notification',
            defaultColor: Colors.white,
            playSound: true,
            enableLights: true,
          ),
        ],
        // Channel groups are only visual and are not required
        channelGroups: [
          NotificationChannelGroup(
            channelGroupKey: 'app_channel_group',
            channelGroupName: 'Linked group',
          ),
        ],
        debug: false,
      );
    }
  }

  Future<void> handlePermission() async {
    if (!await awesomeNotifications!.isNotificationAllowed()) {
      await awesomeNotifications!.requestPermissionToSendNotifications(
        channelKey: 'app_channel',
        permissions: [
          NotificationPermission.Sound,
          NotificationPermission.Alert,
          NotificationPermission.Light,
        ],
      );
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    Map<String, String>? payload,
    String? key,
    bool message = false,
  }) async {
    await init();
    await awesomeNotifications?.createNotification(
      content: NotificationContent(
        id: id,
        channelKey: key ?? 'app_channel',
        actionType: ActionType.Default,
        title: title,
        body: body,
        payload: payload,
        summary: "",
        notificationLayout:
            message ? NotificationLayout.Messaging : NotificationLayout.Default,
      ),
    );
  }

  Future<void> mockMessageNotifications() async {
    MessageNotificationModel notificationModel = MessageNotificationModel(
      action_userid: "1",
      content: "Lets travel together",
      postId: "1",
      type: "chat",
      id: '1',
      user_id: '1',
      is_read: false,
    );
    await showNotification(
      id: 1,
      title: "someone sent you a chat",
      body: "",
      message: true,
      payload: notificationModel.toMap(),
    );
    //await NotificationStorage.addNotification(notificationModel);
  }

  Future<void> mockLikeNotifications() async {
    MessageNotificationModel notificationModel = MessageNotificationModel(
      action_userid: "1",
      content: "Liked your post",
      postId: "1",
      type: "like",
      id: '123',
      user_id: '1',
      is_read: false,
    );
    await showNotification(
      id: 2,
      title: "someone Liked your post",
      body: "",
      message: false,
      payload: notificationModel.toMap(),
    );
  }

  Future<void> mockCommentNotifications() async {
    MessageNotificationModel notificationModel = MessageNotificationModel(
      action_userid: "1",
      content: "comment on your post",
      postId: "1",
      type: "comment",
      id: '2',
      user_id: '1',
      is_read: false,
    );
    await showNotification(
      id: 3,
      title: "someone commented on your post",
      body: "",
      message: false,
      payload: notificationModel.toMap(),
    );
    //await NotificationStorage.addNotification(notificationModel);
  }
}
