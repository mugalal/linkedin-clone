import '../models/remote_message.dart';
import 'strategies/chat_notification_strategy.dart';
import 'strategies/strategy.dart';

class Notifier {
  NotificationStrategy? _strategy;

  @pragma("vm:entry-point")
  void setNotificationStrategy(String? type) {
    switch (type) {
      case "chat":
        _strategy = ChatNotificationStrategy();
        break;
    }
  }

  @pragma("vm:entry-point")
  void notify(RemoteMessage message) {
    print("notifier notify ${message.data}");
    setNotificationStrategy(message.data['type']);
    _strategy?.onReceive(message);
  }

  @pragma("vm:entry-point")
  void onTap(Map<String, dynamic>? payload) {
    if (payload?.isNotEmpty ?? false) {
      print("notifier onTap $payload");
      setNotificationStrategy(payload!['type']);
      _strategy?.onTap(payload);
    }
  }
}
