import '../../models/remote_message.dart';

abstract class NotificationStrategy {
  void onTap(Map<String, dynamic> payload);

  void onReceive(RemoteMessage message);
}
