import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ukmc_smart_task_multiplatform/controllers/task_controller.dart';
import 'package:ukmc_smart_task_multiplatform/models/task_item.dart';
import 'package:ukmc_smart_task_multiplatform/services/task_api_service.dart';

Map<String, dynamic> makeTask({
  required int id,
  required String title,
  bool done = false,
  String priority = 'Medium',
  String? deadline,
  String note = '',
}) {
  return <String, dynamic>{
    'id': id,
    'title': title,
    'note': note,
    'priority': priority,
    'deadline': deadline,
    'done': done,
    'created_at': '2026-12-15 09:00:00',
    'updated_at': '2026-12-15 09:00:00',
  };
}

class FakeTaskBackend {
  final List<Map<String, dynamic>> records = <Map<String, dynamic>>[];

  int nextId = 100;

  int readCount = 0;

  int writeCount = 0;

  bool failReads = false;

  bool failWrites = false;

  bool failRefreshAfterWrite = false;

  Completer<void>? readGate;

  http.Response respond(Map<String, dynamic> body, int statusCode) {
    return http.Response(
      jsonEncode(body),
      statusCode,
      headers: <String, String>{
        'content-type': 'application/json; charset=utf-8',
      },
    );
  }

  http.Response error(String message, int statusCode) {
    return respond(<String, dynamic>{
      'success': false,
      'message': message,
    }, statusCode);
  }

  Future<http.Response> handle(http.Request request) async {
    if (request.method == 'GET') {
      readCount++;

      final Completer<void>? gate = readGate;

      if (gate != null) {
        await gate.future;
      }

      if (failReads) {
        return error('Server tidak tersedia.', 500);
      }

      return respond(<String, dynamic>{'success': true, 'data': records}, 200);
    }

    writeCount++;

    if (failWrites) {
      return error('Perubahan task gagal.', 500);
    }

    if (request.method == 'POST') {
      final Map<String, dynamic> body =
          jsonDecode(request.body) as Map<String, dynamic>;

      final int id = nextId++;

      final Map<String, dynamic> task = makeTask(
        id: id,
        title: body['title'] as String,
        note: body['note'] as String,
        priority: body['priority'] as String,
        deadline: body['deadline'] as String?,
      );

      records.insert(0, task);

      afterWrite();

      return respond(<String, dynamic>{
        'success': true,
        'id': id,
        'data': task,
      }, 201);
    }

    final int? id = int.tryParse(request.url.queryParameters['id'] ?? '');

    final int index = records.indexWhere(
      (Map<String, dynamic> task) => task['id'] == id,
    );

    if (index < 0) {
      return error('Task tidak ditemukan.', 404);
    }

    if (request.method == 'PATCH') {
      final Map<String, dynamic> body =
          jsonDecode(request.body) as Map<String, dynamic>;

      records[index].addAll(body);

      afterWrite();

      return respond(<String, dynamic>{
        'success': true,
        'data': records[index],
      }, 200);
    }

    if (request.method == 'DELETE') {
      records.removeAt(index);

      afterWrite();

      return respond(<String, dynamic>{
        'success': true,
        'message': 'Task berhasil dihapus.',
      }, 200);
    }

    return error('Method tidak didukung.', 405);
  }

  void afterWrite() {
    if (failRefreshAfterWrite) {
      failReads = true;
    }
  }
}

void main() {
  group('TaskController', () {
    late FakeTaskBackend backend;

    late MockClient client;

    late TaskApiService service;

    late TaskController controller;

    setUp(() {
      backend = FakeTaskBackend();

      client = MockClient(backend.handle);

      service = TaskApiService(
        client: client,
        baseUrl: 'https://example.com/api',
      );

      controller = TaskController(service);
    });

    tearDown(() {
      controller.dispose();

      service.close();

      client.close();
    });

    test('initial state is empty and consistent', () {
      expect(controller.tasks, isEmpty);
      expect(controller.filteredTasks, isEmpty);
      expect(controller.filter, TaskFilter.all);
      expect(controller.totalCount, 0);
      expect(controller.completedCount, 0);
      expect(controller.incompleteCount, 0);
      expect(controller.overdueCount, 0);
      expect(controller.highPriorityCount, 0);
      expect(controller.completionRate, 0);
      expect(controller.hasLoaded, isFalse);
      expect(controller.isLoading, isFalse);
      expect(controller.isMutating, isFalse);
      expect(controller.isBusy, isFalse);
      expect(controller.canMutate, isFalse);
      expect(controller.needsRefresh, isFalse);
      expect(controller.loadError, isNull);
      expect(controller.mutationError, isNull);
      expect(controller.lastSyncedAt, isNull);
    });

    test('refresh loads server data and statistics', () async {
      backend.records.addAll(<Map<String, dynamic>>[
        makeTask(
          id: 1,
          title: 'Overdue task',
          priority: 'High',
          deadline: '2000-01-01',
        ),
        makeTask(
          id: 2,
          title: 'Completed task',
          done: true,
          priority: 'High',
          deadline: '2000-01-01',
        ),
        makeTask(id: 3, title: 'Normal task'),
      ]);

      final List<bool> busyStates = <bool>[];

      controller.addListener(() {
        busyStates.add(controller.isBusy);
      });

      expect(await controller.refresh(), isTrue);

      expect(controller.totalCount, 3);
      expect(controller.completedCount, 1);
      expect(controller.incompleteCount, 2);
      expect(controller.overdueCount, 1);
      expect(controller.highPriorityCount, 1);
      expect(controller.completionRate, closeTo(1 / 3, 0.001));

      expect(controller.hasLoaded, isTrue);
      expect(controller.canMutate, isTrue);
      expect(controller.lastSyncedAt, isNotNull);
      expect(controller.loadError, isNull);
      expect(busyStates, <bool>[true, false]);
      expect(backend.readCount, 1);

      expect(() => controller.tasks.clear(), throwsUnsupportedError);
    });

    test('filters tasks without additional API requests', () async {
      backend.records.addAll(<Map<String, dynamic>>[
        makeTask(id: 1, title: 'Belum selesai'),
        makeTask(id: 2, title: 'Sudah selesai', done: true),
      ]);

      await controller.refresh();

      expect(controller.filteredTasks, hasLength(2));

      controller.setFilter(TaskFilter.incomplete);

      expect(controller.filteredTasks, hasLength(1));
      expect(controller.filteredTasks.single.id, 1);

      controller.setFilter(TaskFilter.completed);

      expect(controller.filteredTasks, hasLength(1));
      expect(controller.filteredTasks.single.id, 2);

      controller.setFilter(TaskFilter.all);

      expect(controller.filteredTasks, hasLength(2));
      expect(controller.totalCount, 2);
      expect(backend.readCount, 1);

      expect(() => controller.filteredTasks.clear(), throwsUnsupportedError);
    });

    test('create task refreshes data from server', () async {
      await controller.refresh();

      final TaskMutationResult result = await controller.createTask(
        title: 'Task baru',
        note: 'Unicode ✓ 📱',
        priority: TaskPriority.high,
        deadline: '2027-01-05',
      );

      expect(result, TaskMutationResult.success);
      expect(controller.totalCount, 1);
      expect(controller.incompleteCount, 1);
      expect(controller.completedCount, 0);

      final TaskItem task = controller.tasks.single;

      expect(task.title, 'Task baru');
      expect(task.note, 'Unicode ✓ 📱');
      expect(task.priority, TaskPriority.high);
      expect(task.deadline, '2027-01-05');
      expect(task.done, isFalse);

      expect(backend.writeCount, 1);
      expect(backend.readCount, 2);
    });

    test('edit task preserves completion status', () async {
      backend.records.add(
        makeTask(
          id: 1,
          title: 'Task lama',
          done: true,
          priority: 'High',
          deadline: '2027-01-05',
        ),
      );

      await controller.refresh();

      final TaskMutationResult result = await controller.updateTask(
        id: 1,
        title: 'Task diperbarui',
        note: 'Catatan baru',
        priority: TaskPriority.low,
        deadline: null,
      );

      expect(result, TaskMutationResult.success);

      final TaskItem task = controller.tasks.single;

      expect(task.title, 'Task diperbarui');
      expect(task.note, 'Catatan baru');
      expect(task.priority, TaskPriority.low);
      expect(task.deadline, isNull);
      expect(task.done, isTrue);

      expect(controller.completedCount, 1);
      expect(backend.readCount, 2);
    });

    test('complete and reopen tasks update statistics', () async {
      backend.records.add(makeTask(id: 1, title: 'Task status'));

      await controller.refresh();

      final TaskMutationResult completed = await controller.setDone(
        id: 1,
        done: true,
      );

      expect(completed, TaskMutationResult.success);
      expect(controller.completedCount, 1);
      expect(controller.incompleteCount, 0);
      expect(controller.completionRate, 1);

      controller.setFilter(TaskFilter.incomplete);

      expect(controller.filteredTasks, isEmpty);

      final TaskMutationResult reopened = await controller.setDone(
        id: 1,
        done: false,
      );

      expect(reopened, TaskMutationResult.success);
      expect(controller.completedCount, 0);
      expect(controller.incompleteCount, 1);
      expect(controller.completionRate, 0);
      expect(controller.filteredTasks, hasLength(1));
      expect(backend.writeCount, 2);
      expect(backend.readCount, 3);
    });

    test('delete task refreshes collection', () async {
      backend.records.add(makeTask(id: 1, title: 'Task untuk dihapus'));

      await controller.refresh();

      final TaskMutationResult result = await controller.deleteTask(1);

      expect(result, TaskMutationResult.success);
      expect(controller.tasks, isEmpty);
      expect(controller.totalCount, 0);
      expect(controller.completionRate, 0);
      expect(backend.records, isEmpty);
      expect(backend.readCount, 2);
    });

    test('initial load failure can be retried', () async {
      backend.failReads = true;

      expect(await controller.refresh(), isFalse);

      expect(controller.loadError, 'Server tidak tersedia.');

      expect(controller.hasLoaded, isFalse);
      expect(controller.needsRefresh, isTrue);
      expect(controller.canMutate, isFalse);
      expect(controller.isBusy, isFalse);

      backend.failReads = false;

      expect(await controller.refresh(), isTrue);

      expect(controller.loadError, isNull);
      expect(controller.needsRefresh, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.canMutate, isTrue);
    });

    test('failed refresh preserves previous data', () async {
      backend.records.add(makeTask(id: 1, title: 'Data sebelumnya'));

      await controller.refresh();

      final DateTime? previousSync = controller.lastSyncedAt;

      backend.failReads = true;

      expect(await controller.refresh(), isFalse);

      expect(controller.tasks, hasLength(1));

      expect(controller.tasks.single.title, 'Data sebelumnya');

      expect(controller.loadError, isNotNull);
      expect(controller.lastSyncedAt, previousSync);
      expect(controller.needsRefresh, isTrue);
      expect(controller.canMutate, isFalse);
    });

    test('failed mutation requires refresh before retry', () async {
      await controller.refresh();

      backend.failWrites = true;

      final TaskMutationResult result = await controller.createTask(
        title: 'Task gagal',
        note: '',
        priority: TaskPriority.medium,
        deadline: null,
      );

      expect(result, TaskMutationResult.failed);

      expect(controller.mutationError, 'Perubahan task gagal.');

      expect(controller.isBusy, isFalse);
      expect(controller.needsRefresh, isTrue);
      expect(controller.canMutate, isFalse);

      final TaskMutationResult blocked = await controller.createTask(
        title: 'Percobaan ulang',
        note: '',
        priority: TaskPriority.medium,
        deadline: null,
      );

      expect(blocked, TaskMutationResult.unavailable);
      expect(backend.writeCount, 1);
      expect(backend.records, isEmpty);

      backend.failWrites = false;

      expect(await controller.refresh(), isTrue);
      expect(controller.mutationError, isNull);
      expect(controller.canMutate, isTrue);
    });

    test('saved mutation and failed refresh are distinguished', () async {
      await controller.refresh();

      backend.failRefreshAfterWrite = true;

      final TaskMutationResult result = await controller.createTask(
        title: 'Task tersimpan',
        note: '',
        priority: TaskPriority.medium,
        deadline: null,
      );

      expect(result, TaskMutationResult.refreshFailed);

      expect(backend.records, hasLength(1));
      expect(controller.tasks, isEmpty);
      expect(controller.needsRefresh, isTrue);
      expect(controller.canMutate, isFalse);
      expect(controller.loadError, isNotNull);

      expect(controller.mutationError, contains('berhasil disimpan'));

      backend.failReads = false;
      backend.failRefreshAfterWrite = false;

      expect(await controller.refresh(), isTrue);

      expect(controller.tasks, hasLength(1));
      expect(controller.tasks.single.title, 'Task tersimpan');
      expect(controller.canMutate, isTrue);
      expect(backend.writeCount, 1);
    });

    test('concurrent operations are blocked', () async {
      final Completer<void> gate = Completer<void>();

      backend.readGate = gate;

      final Future<bool> pending = controller.refresh();

      expect(controller.isLoading, isTrue);
      expect(controller.isBusy, isTrue);

      expect(await controller.refresh(), isFalse);

      final TaskMutationResult blocked = await controller.createTask(
        title: 'Task ganda',
        note: '',
        priority: TaskPriority.low,
        deadline: null,
      );

      expect(blocked, TaskMutationResult.busy);
      expect(backend.writeCount, 0);

      gate.complete();

      expect(await pending, isTrue);
      expect(controller.isBusy, isFalse);
      expect(backend.readCount, 1);

      final Completer<void> mutationGate = Completer<void>();

      backend.readGate = mutationGate;

      final Future<TaskMutationResult> firstMutation = controller.createTask(
        title: 'Task pertama',
        note: '',
        priority: TaskPriority.medium,
        deadline: null,
      );

      expect(controller.isMutating, isTrue);

      final TaskMutationResult duplicate = await controller.createTask(
        title: 'Task kedua',
        note: '',
        priority: TaskPriority.medium,
        deadline: null,
      );

      expect(duplicate, TaskMutationResult.busy);

      mutationGate.complete();

      expect(await firstMutation, TaskMutationResult.success);

      expect(backend.writeCount, 1);
      expect(controller.totalCount, 1);
      expect(controller.isBusy, isFalse);
    });

    test('disposed controller ignores pending responses', () async {
      final Completer<void> gate = Completer<void>();

      backend.readGate = gate;

      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      final Future<bool> pending = controller.refresh();

      expect(notifications, 1);

      controller.dispose();

      gate.complete();

      expect(await pending, isFalse);
      expect(notifications, 1);
      expect(controller.canMutate, isFalse);

      expect(await controller.refresh(), isFalse);

      final TaskMutationResult result = await controller.deleteTask(1);

      expect(result, TaskMutationResult.unavailable);

      expect(backend.writeCount, 0);
    });
  });
}
