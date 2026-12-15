import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ukmc_smart_task_multiplatform/main.dart';
import 'package:ukmc_smart_task_multiplatform/services/task_api_service.dart';

import 'task_controller_test.dart' show FakeTaskBackend, makeTask;

Future<void> setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;

  addTearDown(tester.view.resetPhysicalSize);

  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> pumpApplication(
  WidgetTester tester,
  FakeTaskBackend backend,
) async {
  final MockClient client = MockClient(backend.handle);

  final TaskApiService service = TaskApiService(
    client: client,
    baseUrl: 'https://example.com/api',
  );

  addTearDown(client.close);
  addTearDown(service.close);

  await tester.pumpWidget(SmartTaskApp(api: service));

  await tester.pumpAndSettle();
}

Future<void> openTasks(WidgetTester tester) async {
  await tester.tap(find.text('Tasks'));
  await tester.pumpAndSettle();
}

Future<void> openTaskMenu(WidgetTester tester, int id) async {
  final Finder menu = find.byKey(ValueKey<String>('task-menu-$id'));

  await tester.ensureVisible(menu);
  await tester.tap(menu);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('compact dashboard uses NavigationBar', (tester) async {
    await setViewport(tester, const Size(390, 844));

    final FakeTaskBackend backend = FakeTaskBackend();

    await pumpApplication(tester, backend);

    expect(find.byType(NavigationBar), findsOneWidget);

    expect(find.byType(NavigationRail), findsNothing);

    expect(find.byKey(const Key('statistics-compact')), findsOneWidget);

    expect(find.text('UKMC Smart Task'), findsOneWidget);

    expect(backend.readCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expanded dashboard uses rail and wide statistics', (
    tester,
  ) async {
    await setViewport(tester, const Size(1440, 900));

    final FakeTaskBackend backend = FakeTaskBackend();

    await pumpApplication(tester, backend);

    expect(find.byType(NavigationRail), findsOneWidget);

    expect(find.byType(NavigationBar), findsNothing);

    expect(find.byKey(const Key('statistics-wide')), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation preserves selected page after resize', (
    tester,
  ) async {
    await setViewport(tester, const Size(390, 844));

    final FakeTaskBackend backend = FakeTaskBackend();

    backend.records.add(makeTask(id: 1, title: 'Tugas responsif'));

    await pumpApplication(tester, backend);
    await openTasks(tester);

    expect(find.byKey(const Key('tasks-one-column')), findsOneWidget);

    tester.view.physicalSize = const Size(1440, 900);

    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);

    expect(find.text('Daftar tugas'), findsOneWidget);

    expect(find.byKey(const Key('tasks-two-columns')), findsOneWidget);

    expect(find.text('Tugas responsif'), findsOneWidget);

    expect(backend.readCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('create task and dashboard statistics update', (tester) async {
    await setViewport(tester, const Size(390, 844));

    final FakeTaskBackend backend = FakeTaskBackend();

    await pumpApplication(tester, backend);
    await openTasks(tester);

    expect(find.text('Belum ada tugas'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-task-button')));

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('save-task-form')));

    await tester.pumpAndSettle();

    expect(find.text('Judul wajib diisi.'), findsOneWidget);

    final Finder titleInput = find.byKey(const Key('task-title-input'));

    await tester.ensureVisible(titleInput);

    await tester.enterText(titleInput, 'Tugas praktikum baru');

    await tester.tap(find.byKey(const Key('save-task-form')));

    await tester.pumpAndSettle();

    expect(find.text('Tugas praktikum baru'), findsOneWidget);

    expect(backend.records, hasLength(1));

    expect(backend.records.single['priority'], 'Medium');

    expect(backend.writeCount, 1);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Dashboard'),
      ),
    );

    await tester.pumpAndSettle();

    final Text total = tester.widget<Text>(
      find.byKey(const ValueKey<String>('stat-Total tugas')),
    );

    expect(total.data, '1');
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit task can change title and clear deadline', (tester) async {
    await setViewport(tester, const Size(390, 844));

    final FakeTaskBackend backend = FakeTaskBackend();

    backend.records.add(
      makeTask(
        id: 1,
        title: 'Judul awal',
        deadline: '2027-01-05',
        priority: 'High',
      ),
    );

    await pumpApplication(tester, backend);
    await openTasks(tester);
    await openTaskMenu(tester, 1);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    final Finder titleInput = find.byKey(const Key('task-title-input'));

    await tester.enterText(titleInput, 'Judul diperbarui');

    final Finder clearDeadline = find.byKey(const Key('clear-deadline'));

    await tester.ensureVisible(clearDeadline);
    await tester.tap(clearDeadline);

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('save-task-form')));

    await tester.pumpAndSettle();

    expect(find.text('Judul diperbarui'), findsOneWidget);

    expect(backend.records.single['deadline'], isNull);

    expect(backend.records.single['priority'], 'High');

    expect(backend.records.single['done'], isFalse);

    expect(tester.takeException(), isNull);
  });

  testWidgets('complete task and apply status filters', (tester) async {
    await setViewport(tester, const Size(390, 844));

    final FakeTaskBackend backend = FakeTaskBackend();

    backend.records.add(makeTask(id: 1, title: 'Tugas status'));

    await pumpApplication(tester, backend);
    await openTasks(tester);

    final Finder checkbox = find.byKey(const ValueKey<String>('task-done-1'));

    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(backend.records.single['done'], isTrue);

    await tester.tap(find.byKey(const ValueKey<String>('filter-incomplete')));

    await tester.pumpAndSettle();

    expect(find.text('Tugas status'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('filter-completed')));

    await tester.pumpAndSettle();

    expect(find.text('Tugas status'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('delete confirmation supports cancel and delete', (tester) async {
    await setViewport(tester, const Size(390, 844));

    final FakeTaskBackend backend = FakeTaskBackend();

    backend.records.add(makeTask(id: 1, title: 'Tugas untuk dihapus'));

    await pumpApplication(tester, backend);
    await openTasks(tester);
    await openTaskMenu(tester, 1);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(backend.records, hasLength(1));
    expect(backend.writeCount, 0);

    await openTaskMenu(tester, 1);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('confirm-delete-task')));

    await tester.pumpAndSettle();

    expect(backend.records, isEmpty);

    expect(find.text('Tugas untuk dihapus'), findsNothing);

    expect(backend.writeCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('initial load failure provides recovery action', (tester) async {
    await setViewport(tester, const Size(390, 844));

    final FakeTaskBackend backend = FakeTaskBackend();

    backend.failReads = true;

    await pumpApplication(tester, backend);

    expect(find.text('Server tidak tersedia.'), findsOneWidget);

    backend.failReads = false;

    await tester.tap(find.byKey(const Key('retry-load')));

    await tester.pumpAndSettle();

    expect(find.text('Server tidak tersedia.'), findsNothing);

    expect(backend.readCount, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('About displays multi-platform checklist', (tester) async {
    await setViewport(tester, const Size(390, 844));

    final FakeTaskBackend backend = FakeTaskBackend();

    await pumpApplication(tester, backend);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('About'),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Multi-Platform Checklist'), findsOneWidget);

    expect(find.text('Android APK'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
