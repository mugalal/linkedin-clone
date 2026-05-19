import 'package:flutter_test/flutter_test.dart';
import 'package:project/config/app_config.dart';

void main() {
  test('AppConfig provides a development API URL fallback', () {
    expect(AppConfig.apiUrl, isNotEmpty);
  });
}
