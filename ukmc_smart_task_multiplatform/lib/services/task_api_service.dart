import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/task_item.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  final int? statusCode;

  @override
  String toString() => message;
}

class TaskApiService {
  TaskApiService({
    http.Client? client,
    this.baseUrl,
    this.timeout = AppConfig.requestTimeout,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  final http.Client _client;

  final bool _ownsClient;

  final String? baseUrl;

  final Duration timeout;

  static const Map<String, String> _headers = <String, String>{
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=utf-8',
  };

  Future<List<TaskItem>> fetchTasks() async {
    final Map<String, dynamic> body = await _request(
      method: 'GET',
      expectedStatus: 200,
    );

    final Object? data = body['data'];

    if (data is! List<dynamic>) {
      throw const ApiException('Format daftar task dari server tidak valid.');
    }

    final List<TaskItem> tasks = <TaskItem>[];

    for (final Object? item in data) {
      tasks.add(_decodeTask(item));
    }

    return List<TaskItem>.unmodifiable(tasks);
  }

  Future<TaskItem> createTask({
    required String title,
    required String note,
    required TaskPriority priority,
    required String? deadline,
  }) async {
    final Map<String, dynamic> body = await _request(
      method: 'POST',
      expectedStatus: 201,
      data: <String, dynamic>{
        'title': title.trim(),
        'note': note.trim(),
        'priority': priority.label,
        'deadline': deadline,
      },
    );

    return _decodeTask(body['data']);
  }

  Future<TaskItem> updateTask({
    required int id,
    required String title,
    required String note,
    required TaskPriority priority,
    required String? deadline,
  }) async {
    final Map<String, dynamic> body = await _request(
      method: 'PATCH',
      expectedStatus: 200,
      id: id,
      data: <String, dynamic>{
        'title': title.trim(),
        'note': note.trim(),
        'priority': priority.label,
        'deadline': deadline,
      },
    );

    return _decodeTask(body['data']);
  }

  Future<TaskItem> setDone({required int id, required bool done}) async {
    final Map<String, dynamic> body = await _request(
      method: 'PATCH',
      expectedStatus: 200,
      id: id,
      data: <String, dynamic>{'done': done},
    );

    return _decodeTask(body['data']);
  }

  Future<void> deleteTask(int id) async {
    await _request(method: 'DELETE', expectedStatus: 200, id: id);
  }

  TaskItem _decodeTask(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const ApiException('Format task dari server tidak valid.');
    }

    try {
      return TaskItem.fromJson(value);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<Map<String, dynamic>> _request({
    required String method,
    required int expectedStatus,
    int? id,
    Map<String, dynamic>? data,
  }) async {
    final Uri endpoint;

    try {
      endpoint = AppConfig.buildTaskEndpoint(baseUrl: baseUrl, id: id);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }

    final String? encodedBody = data == null ? null : jsonEncode(data);

    final http.Response response;

    try {
      final Future<http.Response> pendingRequest;

      switch (method) {
        case 'GET':
          pendingRequest = _client.get(
            endpoint,
            headers: <String, String>{'Accept': 'application/json'},
          );
          break;

        case 'POST':
          pendingRequest = _client.post(
            endpoint,
            headers: _headers,
            body: encodedBody,
          );
          break;

        case 'PATCH':
          pendingRequest = _client.patch(
            endpoint,
            headers: _headers,
            body: encodedBody,
          );
          break;

        case 'DELETE':
          pendingRequest = _client.delete(
            endpoint,
            headers: <String, String>{'Accept': 'application/json'},
          );
          break;

        default:
          throw const ApiException('HTTP method tidak didukung.');
      }

      response = await pendingRequest.timeout(timeout);
    } on TimeoutException {
      throw const ApiException(
        'Server tidak merespons tepat waktu. '
        'Muat ulang data sebelum mencoba kembali.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. '
        'Periksa koneksi dan alamat API.',
      );
    }

    final Object? decoded;

    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException(
        'Respons server bukan JSON yang valid '
        '(HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw ApiException(
        'Struktur respons server tidak valid.',
        statusCode: response.statusCode,
      );
    }

    final Object? serverMessage = decoded['message'];

    final String fallbackMessage =
        'Permintaan gagal '
        '(HTTP ${response.statusCode}).';

    if (response.statusCode != expectedStatus || decoded['success'] != true) {
      throw ApiException(
        serverMessage is String && serverMessage.trim().isNotEmpty
            ? serverMessage
            : fallbackMessage,
        statusCode: response.statusCode,
      );
    }

    return decoded;
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
