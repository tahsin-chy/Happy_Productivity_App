
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/task_model.dart';
import 'package:flutter/foundation.dart';
class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:4001/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:4001/api';
    }

    return 'http://localhost:4001/api';
  }

  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
  };

  // Get all tasks
  Future<List<Task>> getTasks() async {
    final response = await http.get(
      Uri.parse('$baseUrl/tasks'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> tasks = data['tasks'];

      return tasks
          .map((item) => Task.fromJson(item))
          .toList();
    }

    throw Exception('Failed to load tasks: ${response.body}');
  }

  // Create a new task
  Future<Task> createTask(Task task) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tasks'),
      headers: headers,
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Task.fromJson(data['task']);
    }

    throw Exception('Failed to create task: ${response.body}');
  }

  // Update an existing task
  Future<Task> updateTask(Task task) async {
    if (task.id == null) {
      throw Exception('Task ID is missing.');
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/tasks/${task.id}'),
      headers: headers,
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Task.fromJson(data['task']);
    }

    throw Exception('Failed to update task: ${response.body}');
  }

  // Delete a task
  Future<void> deleteTask(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete task: ${response.body}');
    }
  }
}
