enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const TaskPriority(this.label);

  final String label;

  static TaskPriority fromJson(Object? value) {
    for (final TaskPriority priority in values) {
      if (priority.label == value) {
        return priority;
      }
    }

    throw const FormatException('Priority task tidak valid.');
  }
}

enum TaskFilter {
  all('Semua'),
  incomplete('Belum'),
  completed('Selesai');

  const TaskFilter(this.label);

  final String label;
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.note,
    required this.priority,
    required this.deadline,
    required this.done,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;

  final String title;

  final String note;

  final TaskPriority priority;

  final String? deadline;

  final bool done;

  final String createdAt;

  final String updatedAt;

  DateTime? get deadlineDate {
    final String? value = deadline;

    if (value == null) {
      return null;
    }

    return DateTime.parse(value);
  }

  bool get isOverdue {
    return isOverdueAt(DateTime.now());
  }

  bool isOverdueAt(DateTime referenceDate) {
    final DateTime? dueDate = deadlineDate;

    if (done || dueDate == null) {
      return false;
    }

    final DateTime today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );

    return dueDate.isBefore(today);
  }

  bool matchesFilter(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return true;

      case TaskFilter.incomplete:
        return !done;

      case TaskFilter.completed:
        return done;
    }
  }

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    final int? id = int.tryParse(json['id'].toString());

    if (id == null || id <= 0) {
      throw const FormatException('ID task dari server tidak valid.');
    }

    final Object? title = json['title'];

    if (title is! String || title.trim().isEmpty) {
      throw const FormatException('Judul task dari server tidak valid.');
    }

    final Object? note = json['note'];

    if (note != null && note is! String) {
      throw const FormatException('Catatan task dari server tidak valid.');
    }

    return TaskItem(
      id: id,
      title: title,
      note: note as String? ?? '',
      priority: TaskPriority.fromJson(json['priority']),
      deadline: _parseDeadline(json['deadline']),
      done: _parseDone(json['done']),
      createdAt: _parseTimestamp(json['created_at'], 'created_at'),
      updatedAt: _parseTimestamp(json['updated_at'], 'updated_at'),
    );
  }

  static bool _parseDone(Object? value) {
    if (value == true || value == 1 || value == '1') {
      return true;
    }

    if (value == false || value == 0 || value == '0') {
      return false;
    }

    throw const FormatException('Status task dari server tidak valid.');
  }

  static String? _parseDeadline(Object? value) {
    if (value == null || value == '') {
      return null;
    }

    if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      throw const FormatException('Format deadline tidak valid.');
    }

    final DateTime? parsed = DateTime.tryParse(value);

    if (parsed == null || parsed.year < 1000 || formatDate(parsed) != value) {
      throw const FormatException('Tanggal deadline tidak valid.');
    }

    return value;
  }

  static String _parseTimestamp(Object? value, String field) {
    if (value is! String ||
        value.trim().isEmpty ||
        DateTime.tryParse(value) == null) {
      throw FormatException('Timestamp $field tidak valid.');
    }

    return value;
  }

  static String formatDate(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');

    final String month = date.month.toString().padLeft(2, '0');

    final String day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'note': note,
      'priority': priority.label,
      'deadline': deadline,
      'done': done,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
