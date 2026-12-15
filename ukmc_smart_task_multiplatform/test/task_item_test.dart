import 'package:flutter_test/flutter_test.dart';
import 'package:ukmc_smart_task_multiplatform/models/task_item.dart';

Map<String, dynamic> sampleTask({
  Object id = 1,
  Object done = false,
  Object? deadline = '2026-12-20',
}) {
  return <String, dynamic>{
    'id': id,
    'title': 'Praktikum Flutter',
    'note': 'Pengujian Unicode ✓ 📱',
    'priority': 'High',
    'deadline': deadline,
    'done': done,
    'created_at': '2026-12-15 09:00:00',
    'updated_at': '2026-12-15 09:00:00',
  };
}

void main() {
  group('TaskItem', () {
    test('parses backend JSON correctly', () {
      final TaskItem task = TaskItem.fromJson(sampleTask());

      expect(task.id, 1);
      expect(task.title, 'Praktikum Flutter');
      expect(task.note, 'Pengujian Unicode ✓ 📱');
      expect(task.priority, TaskPriority.high);
      expect(task.deadline, '2026-12-20');
      expect(task.done, isFalse);
    });

    test('accepts string ID', () {
      final TaskItem task = TaskItem.fromJson(sampleTask(id: '12'));

      expect(task.id, 12);
    });

    test('supports compatible completed values', () {
      for (final Object value in <Object>[true, 1, '1']) {
        final TaskItem task = TaskItem.fromJson(sampleTask(done: value));

        expect(task.done, isTrue);
      }
    });

    test('supports compatible incomplete values', () {
      for (final Object value in <Object>[false, 0, '0']) {
        final TaskItem task = TaskItem.fromJson(sampleTask(done: value));

        expect(task.done, isFalse);
      }
    });

    test('supports null deadline', () {
      final TaskItem task = TaskItem.fromJson(sampleTask(deadline: null));

      expect(task.deadline, isNull);
      expect(task.deadlineDate, isNull);
      expect(task.isOverdueAt(DateTime(2026, 12, 25)), isFalse);
    });

    test('detects overdue incomplete task', () {
      final TaskItem task = TaskItem.fromJson(sampleTask());

      expect(task.isOverdueAt(DateTime(2026, 12, 21)), isTrue);
    });

    test('deadline today is not overdue', () {
      final TaskItem task = TaskItem.fromJson(sampleTask());

      expect(task.isOverdueAt(DateTime(2026, 12, 20, 23, 59)), isFalse);
    });

    test('completed task is not overdue', () {
      final TaskItem task = TaskItem.fromJson(sampleTask(done: true));

      expect(task.isOverdueAt(DateTime(2026, 12, 25)), isFalse);
    });

    test('filters incomplete tasks correctly', () {
      final TaskItem task = TaskItem.fromJson(sampleTask());

      expect(task.matchesFilter(TaskFilter.all), isTrue);

      expect(task.matchesFilter(TaskFilter.incomplete), isTrue);

      expect(task.matchesFilter(TaskFilter.completed), isFalse);
    });

    test('filters completed tasks correctly', () {
      final TaskItem task = TaskItem.fromJson(sampleTask(done: true));

      expect(task.matchesFilter(TaskFilter.all), isTrue);

      expect(task.matchesFilter(TaskFilter.incomplete), isFalse);

      expect(task.matchesFilter(TaskFilter.completed), isTrue);
    });

    test('formats dates for API', () {
      expect(TaskItem.formatDate(DateTime(2027, 1, 5)), '2027-01-05');
    });

    test('rejects impossible deadline', () {
      expect(
        () => TaskItem.fromJson(sampleTask(deadline: '2027-02-30')),
        throwsFormatException,
      );
    });

    test('rejects invalid priority', () {
      final Map<String, dynamic> data = sampleTask();

      data['priority'] = 'Urgent';

      expect(() => TaskItem.fromJson(data), throwsFormatException);
    });

    test('rejects invalid status', () {
      expect(
        () => TaskItem.fromJson(sampleTask(done: 'yes')),
        throwsFormatException,
      );
    });

    test('rejects invalid ID', () {
      expect(() => TaskItem.fromJson(sampleTask(id: 0)), throwsFormatException);
    });

    test('rejects empty title', () {
      final Map<String, dynamic> data = sampleTask();

      data['title'] = '   ';

      expect(() => TaskItem.fromJson(data), throwsFormatException);
    });

    test('rejects invalid timestamp', () {
      final Map<String, dynamic> data = sampleTask();

      data['created_at'] = 'invalid';

      expect(() => TaskItem.fromJson(data), throwsFormatException);
    });

    test('JSON serialization round trip', () {
      final Map<String, dynamic> data = sampleTask();

      final TaskItem task = TaskItem.fromJson(data);

      expect(task.toJson(), data);
    });
  });
}
