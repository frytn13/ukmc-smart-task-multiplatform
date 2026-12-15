import 'package:flutter_test/flutter_test.dart';
import 'package:ukmc_smart_task_multiplatform/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('creates local API endpoint', () {
      final Uri endpoint = AppConfig.buildTaskEndpoint(
        baseUrl: 'http://127.0.0.1:8085',
      );

      expect(endpoint.toString(), 'http://127.0.0.1:8085/tasks.php');
    });

    test('creates Android emulator endpoint', () {
      final Uri endpoint = AppConfig.buildTaskEndpoint(
        baseUrl: 'http://10.0.2.2:8085',
      );

      expect(endpoint.toString(), 'http://10.0.2.2:8085/tasks.php');
    });

    test('removes trailing slashes', () {
      final Uri endpoint = AppConfig.buildTaskEndpoint(
        baseUrl: 'https://example.com/ukmc_api///',
      );

      expect(endpoint.toString(), 'https://example.com/ukmc_api/tasks.php');
    });

    test('adds task ID query parameter', () {
      final Uri endpoint = AppConfig.buildTaskEndpoint(
        baseUrl: 'https://example.com/ukmc_api',
        id: 12,
      );

      expect(endpoint.queryParameters['id'], '12');
    });

    test('rejects empty API URL', () {
      expect(
        () => AppConfig.buildTaskEndpoint(baseUrl: ''),
        throwsFormatException,
      );
    });

    test('rejects invalid API URL', () {
      expect(
        () => AppConfig.buildTaskEndpoint(baseUrl: 'invalid-url'),
        throwsFormatException,
      );
    });

    test('rejects unsupported scheme', () {
      expect(
        () => AppConfig.buildTaskEndpoint(baseUrl: 'ftp://example.com'),
        throwsFormatException,
      );
    });

    test('rejects existing query parameters', () {
      expect(
        () => AppConfig.buildTaskEndpoint(
          baseUrl: 'https://example.com/api?test=1',
        ),
        throwsFormatException,
      );
    });

    test('rejects invalid task ID', () {
      expect(
        () => AppConfig.buildTaskEndpoint(
          baseUrl: 'https://example.com/api',
          id: 0,
        ),
        throwsFormatException,
      );
    });
  });
}
