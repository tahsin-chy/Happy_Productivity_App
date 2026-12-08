
import 'package:flutter/material.dart';

class Task {
  Task({
    this.id,
    required this.name,
    required this.time,
    required this.duration,
    required this.priority,
    DateTime? date,
    this.completed = false,
    this.resource,
  }) : date = date ?? DateTime.now();

  final String? id;
  final String name;
  final TimeOfDay time;
  final int duration;
  final String priority;
  final DateTime date;
  bool completed;
  final String? resource;

  // Convert Task object into JSON for the REST API
  Map<String, dynamic> toJson() {
    return {
      'title': name,
      'description': '',
      'priority': priority,
      'completed': completed,
      'time':
          '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}',
      'duration': duration,
      'date': date.toIso8601String(),
      'resource': resource,
    };
  }

  // Convert JSON received from the REST API into a Task object
  factory Task.fromJson(Map<String, dynamic> json) {
    final timeParts = (json['time'] ?? '09:00')
        .toString()
        .split(':');

    return Task(
      id: json['id']?.toString(),
      name: (json['title'] ?? '').toString(),
      time: TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      ),
      duration: (json['duration'] as num?)?.toInt() ?? 30,
      priority: (json['priority'] ?? 'Medium').toString(),
      date: DateTime.tryParse(
            (json['date'] ?? '').toString(),
          ) ??
          DateTime.now(),
      completed: json['completed'] == true,
      resource: json['resource']?.toString() ??
          json['description']?.toString(),
    );
  }
}
