import 'package:socket_io_client/socket_io_client.dart' as IO;

import 'package:project/config/app_config.dart';
import '../notifications/notification_helper.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  static WebSocketService get instance => _instance;
  WebSocketService._internal();

  late IO.Socket _socket;

  void connect(String userId) {
    _socket = IO.io(AppConfig.apiUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    _socket.connect();

    _socket.onConnect((_) {
      print('🔌 Connected to WebSocket');
      _socket.emit('join', userId); // ينضم لغرفته
    });

    _socket.on('notification', (data) {
      print("🔔 إشعار جديد: $data");
      NotificationHelper().showNotification(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        title: data['username'],
        body: data['content'],
        payload: {'type': data['type'], 'postId': data['postId'].toString()},
      );
    });

    _socket.onDisconnect((_) => print('❌ Disconnected from WebSocket'));
  }

  void disconnect() {
    _socket.disconnect();
  }

  void send(String event, dynamic data) {
    _socket.emit(event, data);
  }
}
