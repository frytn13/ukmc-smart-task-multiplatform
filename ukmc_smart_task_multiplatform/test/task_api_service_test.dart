import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ukmc_smart_task_multiplatform/models/task_item.dart';
import 'package:ukmc_smart_task_multiplatform/services/task_api_service.dart';

Map<String, dynamic> sampleTask({bool done = false}) {
  return <String, dynamic>{
    'id': 1,
    'title': 'Praktikum Flutter',
    'note': 'Unicode ✓ 📱',
    'priority': 'High',
    'deadline': '2026-12-20',
    'done': done,
    'created_at': '2026-12-15 09:00:00',
    'updated_at': '2026-12-15 09:00:00',
  };
}

http.Response jsonResponse(Map<String, dynamic> data, int statusCode) {
  return http.Response(
    jsonEncode(data),
    statusCode,
    headers: <String, String>{
      'content-type': 'application/json; charset=utf-8',
    },
  );
}

TaskApiService buildService(
  Future<http.Response> Function(http.Request request) handler, {
  Duration timeout = const Duration(seconds: 15),
}) {
  final MockClient client = MockClient(handler);

  addTearDown(client.close);

  final TaskApiService service = TaskApiService(
    client: client,
    baseUrl: 'https://example.com/api',
    timeout: timeout,
  );

  addTearDown(service.close);

  return service;
}

void main() {
  group('TaskApiService', () {
    test('GET returns task list and preserves Unicode', () async {
      final TaskApiService service = buildService((http.Request request) async {
        expect(request.method, 'GET');

        expect(request.url.toString(), 'https://example.com/api/tasks.php');

        return jsonResponse(<String, dynamic>{
          'success': true,
          'data': <Map<String, dynamic>>[sampleTask()],
        }, 200);
      });

      final List<TaskItem> tasks = await service.fetchTasks();

      expect(tasks, hasLength(1));
      expect(tasks.first.id, 1);
      expect(tasks.first.note, 'Unicode ✓ 📱');
    });

    test('GET supports empty task list', () async {
      final TaskApiService service = buildService(
        (_) async => jsonResponse(<String, dynamic>{
          'success': true,
          'data': <dynamic>[],
        }, 200),
      );

      expect(await service.fetchTasks(), isEmpty);
    });

    test('POST sends complete task payload', () async {
      final TaskApiService service = buildService((http.Request request) async {
        expect(request.method, 'POST');

        expect(jsonDecode(request.body), <String, dynamic>{
          'title': 'Praktikum Flutter',
          'note': 'Unicode ✓ 📱',
          'priority': 'High',
          'deadline': '2026-12-20',
        });

        return jsonResponse(<String, dynamic>{
          'success': true,
          'id': 1,
          'data': sampleTask(),
        }, 201);
      });

      final TaskItem task = await service.createTask(
        title: '  Praktikum Flutter  ',
        note: ' Unicode ✓ 📱 ',
        priority: TaskPriority.high,
        deadline: '2026-12-20',
      );

      expect(task.id, 1);
      expect(task.done, isFalse);
    });

    test('PATCH updates status without other fields', () async {
      final TaskApiService service = buildService((http.Request request) async {
        expect(request.method, 'PATCH');

        expect(request.url.queryParameters['id'], '1');

        expect(jsonDecode(request.body), <String, dynamic>{'done': true});

        return jsonResponse(<String, dynamic>{
          'success': true,
          'data': sampleTask(done: true),
        }, 200);
      });

      final TaskItem task = await service.setDone(id: 1, done: true);

      expect(task.done, isTrue);
      expect(task.priority, TaskPriority.high);
    });

    test('PATCH updates information without status', () async {
      final TaskApiService service = buildService((http.Request request) async {
        expect(request.method, 'PATCH');

        expect(request.url.queryParameters['id'], '1');

        final Map<String, dynamic> body =
            jsonDecode(request.body) as Map<String, dynamic>;

        expect(body.containsKey('done'), isFalse);

        expect(body, <String, dynamic>{
          'title': 'Task Revisi',
          'note': 'Catatan revisi',
          'priority': 'Low',
          'deadline': null,
        });

        final Map<String, dynamic> updated = sampleTask(done: true)
          ..addAll(body);

        return jsonResponse(<String, dynamic>{
          'success': true,
          'data': updated,
        }, 200);
      });

      final TaskItem task = await service.updateTask(
        id: 1,
        title: 'Task Revisi',
        note: 'Catatan revisi',
        priority: TaskPriority.low,
        deadline: null,
      );

      expect(task.title, 'Task Revisi');
      expect(task.priority, TaskPriority.low);
      expect(task.deadline, isNull);
      expect(task.done, isTrue);
    });

    test('DELETE sends correct task ID', () async {
      final TaskApiService service = buildService((http.Request request) async {
        expect(request.method, 'DELETE');

        expect(request.url.queryParameters['id'], '1');

        return jsonResponse(<String, dynamic>{
          'success': true,
          'message': 'Task berhasil dihapus.',
        }, 200);
      });

      await service.deleteTask(1);
    });

    test('handles backend validation error', () async {
      final TaskApiService service = buildService(
        (_) async => jsonResponse(<String, dynamic>{
          'success': false,
          'message': 'Judul wajib diisi.',
        }, 422),
      );

      await expectLater(
        service.createTask(
          title: '',
          note: '',
          priority: TaskPriority.medium,
          deadline: null,
        ),
        throwsA(
          isA<ApiException>()
              .having(
                (ApiException error) => error.statusCode,
                'statusCode',
                422,
              )
              .having(
                (ApiException error) => error.message,
                'message',
                'Judul wajib diisi.',
              ),
        ),
      );
    });

    test('handles task not found', () async {
      final TaskApiService service = buildService(
        (_) async => jsonResponse(<String, dynamic>{
          'success': false,
          'message': 'Task tidak ditemukan.',
        }, 404),
      );

      await expectLater(
        service.deleteTask(999),
        throwsA(
          isA<ApiException>().having(
            (ApiException error) => error.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });

    test('handles internal server error', () async {
      final TaskApiService service = buildService(
        (_) async => jsonResponse(<String, dynamic>{
          'success': false,
          'message': 'Terjadi kesalahan pada server.',
        }, 500),
      );

      await expectLater(
        service.fetchTasks(),
        throwsA(
          isA<ApiException>().having(
            (ApiException error) => error.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });

    test('rejects success=false with HTTP 200', () async {
      final TaskApiService service = buildService(
        (_) async => jsonResponse(<String, dynamic>{
          'success': false,
          'message': 'Gagal mengambil task.',
        }, 200),
      );

      await expectLater(service.fetchTasks(), throwsA(isA<ApiException>()));
    });

    test('handles HTML response instead of JSON', () async {
      final TaskApiService service = buildService(
        (_) async => http.Response('<html>Server error</html>', 502),
      );

      await expectLater(
        service.fetchTasks(),
        throwsA(
          isA<ApiException>().having(
            (ApiException error) => error.statusCode,
            'statusCode',
            502,
          ),
        ),
      );
    });

    test('rejects malformed task list', () async {
      final TaskApiService service = buildService(
        (_) async => jsonResponse(<String, dynamic>{
          'success': true,
          'data': 'invalid',
        }, 200),
      );

      await expectLater(service.fetchTasks(), throwsA(isA<ApiException>()));
    });

    test('rejects malformed task object', () async {
      final TaskApiService service = buildService(
        (_) async => jsonResponse(<String, dynamic>{
          'success': true,
          'data': <dynamic>[
            <String, dynamic>{'id': 0},
          ],
        }, 200),
      );

      await expectLater(service.fetchTasks(), throwsA(isA<ApiException>()));
    });

    test('handles network failure', () async {
      final TaskApiService service = buildService((_) async {
        throw http.ClientException('Network unavailable');
      });

      await expectLater(service.fetchTasks(), throwsA(isA<ApiException>()));
    });

    test('handles request timeout', () async {
      final Completer<http.Response> completer = Completer<http.Response>();

      addTearDown(() {
        if (!completer.isCompleted) {
          completer.complete(
            jsonResponse(<String, dynamic>{
              'success': true,
              'data': <dynamic>[],
            }, 200),
          );
        }
      });

      final TaskApiService service = buildService(
        (_) => completer.future,
        timeout: const Duration(milliseconds: 30),
      );

      await expectLater(
        service.fetchTasks(),
        throwsA(
          isA<ApiException>().having(
            (ApiException error) => error.message,
            'message',
            contains('tidak merespons'),
          ),
        ),
      );
    });
  });
}
