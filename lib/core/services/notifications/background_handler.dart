import 'models/remote_message.dart';
import 'notification_strategy/notifier.dart';

/// init [AwesomeNotifications] in method body,otherwise notification will not shown
@pragma('vm:entry-point')
Future<void> bgMsgHandler(RemoteMessage? message) async {
  if (message != null) {
    try {
      print("_bgMsgHandler ${message.data}");
      if (message.notification == null) {
        Notifier().notify(message);
      }
    } catch (e, s) {
      print("awesom error ${e.toString()}");
      print("awesom stack ${s.toString()}");
    }
  }
}
