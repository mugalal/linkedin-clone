import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();

  static const String _localAndroidUrl = 'http://10.0.2.2:3000';

  static Map<String, String> get _env {
    try {
      return dotenv.env;
    } catch (_) {
      return const {};
    }
  }

  static String get apiUrl {
    final value = _env['API_URL']?.trim();
    return value == null || value.isEmpty ? _localAndroidUrl : value;
  }

  static String? get stripePublishableKey {
    final value = _env['STRIPE_PUBLISHABLE_KEY']?.trim();
    return value == null || value.isEmpty ? null : value;
  }
}
