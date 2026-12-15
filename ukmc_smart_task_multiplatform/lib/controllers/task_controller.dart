import 'package:flutter/foundation.dart';

import '../models/task_item.dart';
import '../services/task_api_service.dart';

enum TaskMutationResult { success, refreshFailed, failed, busy, unavailable }

class TaskController extends ChangeNotifier {
  TaskController(this._api);

  final TaskApiService _api;

  List<TaskItem> _tasks = const <TaskItem>[];

  TaskFilter _filter = TaskFilter.all;

  bool _isLoading = false;

  bool _isMutating = false;

  bool _hasLoaded = false;

  bool _needsRefresh = false;

  bool _disposed = false;

  String? _loadError;

  String? _mutationError;

  DateTime? _lastSyncedAt;

  List<TaskItem> get tasks => _tasks;

  TaskFilter get filter => _filter;

  bool get isLoading => _isLoading;

  bool get isMutating => _isMutating;

  bool get isBusy => _isLoading || _isMutating;

  bool get hasLoaded => _hasLoaded;

  bool get needsRefresh => _needsRefresh;

  String? get loadError => _loadError;

  String? get mutationError => _mutationError;

  DateTime? get lastSyncedAt => _lastSyncedAt;

  bool get canMutate {
    return !_disposed &&
        !isBusy &&
        _hasLoaded &&
        !_needsRefresh &&
        _loadError == null;
  }

  List<TaskItem> get filteredTasks {
    return List<TaskItem>.unmodifiable(
      _tasks.where((TaskItem task) => task.matchesFilter(_filter)),
    );
  }

  int get totalCount => _tasks.length;

  int get completedCount {
    return _tasks.where((TaskItem task) => task.done).length;
  }

  int get incompleteCount {
    return totalCount - completedCount;
  }

  int get overdueCount {
    return _tasks.where((TaskItem task) => task.isOverdue).length;
  }

  int get highPriorityCount {
    return _tasks
        .where(
          (TaskItem task) => task.priority == TaskPriority.high && !task.done,
        )
        .length;
  }

  double get completionRate {
    if (totalCount == 0) {
      return 0;
    }

    return completedCount / totalCount;
  }

  void setFilter(TaskFilter value) {
    if (_disposed || _filter == value) {
      return;
    }

    _filter = value;

    _notify();
  }

  Future<bool> refresh() async {
    if (_disposed || isBusy) {
      return false;
    }

    _isLoading = true;
    _loadError = null;
    _mutationError = null;

    _notify();

    try {
      return await _fetchFromServer();
    } finally {
      _isLoading = false;

      _notify();
    }
  }

  Future<TaskMutationResult> createTask({
    required String title,
    required String note,
    required TaskPriority priority,
    required String? deadline,
  }) {
    return _runMutation(() async {
      await _api.createTask(
        title: title,
        note: note,
        priority: priority,
        deadline: deadline,
      );
    });
  }

  Future<TaskMutationResult> updateTask({
    required int id,
    required String title,
    required String note,
    required TaskPriority priority,
    required String? deadline,
  }) {
    return _runMutation(() async {
      await _api.updateTask(
        id: id,
        title: title,
        note: note,
        priority: priority,
        deadline: deadline,
      );
    });
  }

  Future<TaskMutationResult> setDone({required int id, required bool done}) {
    return _runMutation(() async {
      await _api.setDone(id: id, done: done);
    });
  }

  Future<TaskMutationResult> deleteTask(int id) {
    return _runMutation(() => _api.deleteTask(id));
  }

  Future<bool> _fetchFromServer() async {
    try {
      final List<TaskItem> result = await _api.fetchTasks();

      if (_disposed) {
        return false;
      }

      _tasks = List<TaskItem>.unmodifiable(result);

      _hasLoaded = true;
      _needsRefresh = false;
      _loadError = null;
      _lastSyncedAt = DateTime.now();

      return true;
    } on ApiException catch (error) {
      if (!_disposed) {
        _loadError = error.message;
        _needsRefresh = true;
      }

      return false;
    } catch (_) {
      if (!_disposed) {
        _loadError = 'Terjadi kesalahan saat mengambil data.';
        _needsRefresh = true;
      }

      return false;
    }
  }

  Future<TaskMutationResult> _runMutation(
    Future<void> Function() operation,
  ) async {
    if (_disposed) {
      return TaskMutationResult.unavailable;
    }

    if (isBusy) {
      return TaskMutationResult.busy;
    }

    if (!canMutate) {
      return TaskMutationResult.unavailable;
    }

    _isMutating = true;
    _mutationError = null;

    _notify();

    try {
      try {
        await operation();
      } on ApiException catch (error) {
        if (_disposed) {
          return TaskMutationResult.unavailable;
        }

        _mutationError = error.message;

        _needsRefresh = true;

        return TaskMutationResult.failed;
      } catch (_) {
        if (_disposed) {
          return TaskMutationResult.unavailable;
        }

        _mutationError = 'Terjadi kesalahan saat memproses task.';

        _needsRefresh = true;

        return TaskMutationResult.failed;
      }

      if (_disposed) {
        return TaskMutationResult.unavailable;
      }

      final bool refreshed = await _fetchFromServer();

      if (_disposed) {
        return TaskMutationResult.unavailable;
      }

      if (!refreshed) {
        _mutationError =
            'Perubahan berhasil disimpan, '
            'tetapi data terbaru gagal dimuat. '
            'Silakan muat ulang data.';

        return TaskMutationResult.refreshFailed;
      }

      return TaskMutationResult.success;
    } finally {
      _isMutating = false;

      _notify();
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    if (_disposed) {
      return;
    }

    _disposed = true;

    super.dispose();
  }
}
