import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:project/features/auth/data/auth_repository.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'dart:developer' as dev;
import 'package:project/config/app_config.dart';

class ApiService {
  final String baseUrl = AppConfig.apiUrl;
  static String wsBaseUrl = AppConfig.apiUrl;
  static const String cloudinaryUploadUrl =
      'https://api.cloudinary.com/v1_1/dstkcosby/image/upload';
  static const String cloudinaryUploadPreset = 'my_presets';

  final Ref ref;
  IO.Socket? _socket;
  String? _userId;
  late String token = '';

  final _typingStatusController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _readStatusController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _unseenCountController = StreamController<int>.broadcast();
  final Set<String> _blockedUsers = {};

  bool get isConnected => _socket?.connected ?? false;

  Stream<Map<String, dynamic>> get onTypingStatus =>
      _typingStatusController.stream;

  Stream<Map<String, dynamic>> get onReadStatus => _readStatusController.stream;

  Stream<int> get onUnseenCount => _unseenCountController.stream;

  ApiService(this.ref) {
    _initializeToken();
  }

  Future<void> _initializeToken() async {
    try {
      final authState = ref.read(authProvider);
      if (authState.isAuthenticated && authState.user != null) {
        final newToken = await ref.read(authRepositoryProvider).getToken();
        if (newToken != null) {
          token = newToken;
          dev.log('Initialized ApiService token', name: 'ApiService');
        } else {
          dev.log('Warning: Token is empty or null', name: 'ApiService');
          token = '';
        }
      } else {
        dev.log('User not authenticated', name: 'ApiService');
        token = '';
      }
    } catch (e) {
      dev.log('Error initializing token: $e', name: 'ApiService');
      token = '';
    }
  }

  Future<bool> _validateToken() async {
    if (token.isEmpty) {
      return false;
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/users/me'),
        headers: {'Authorization': 'Bearer $token'},
      );
      return response.statusCode == 200;
    } catch (e) {
      dev.log('Token validation failed: $e', name: 'ApiService');
      return false;
    }
  }

  Future<void> _refreshTokenIfNeeded() async {
    if (!(await _validateToken())) {
      final authNotifier = ref.read(authProvider.notifier);
      await authNotifier.rehydrateUser();
      final newToken = await ref.read(authRepositoryProvider).getToken();
      if (newToken == null) {
        throw Exception(
          'Authentication failed: Session expired. Please log in again.',
        );
      }
      token = newToken;
      dev.log('Token refreshed', name: 'ApiService');
    }
  }
}
