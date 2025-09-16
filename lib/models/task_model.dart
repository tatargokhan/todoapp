import 'package:flutter/material.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final TaskCategory category;
  final String categoryName;
  final String repeatType;
  final int? customRepeatValue;
  final String? customRepeatUnit;
  final TimeOfDay? reminderTime;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.category = TaskCategory.today,
    this.categoryName = 'Genel',
    this.repeatType = 'Günlük',
    this.customRepeatValue,
    this.customRepeatUnit,
    this.reminderTime,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    TaskCategory? category,
    String? categoryName,
    String? repeatType,
    int? customRepeatValue,
    String? customRepeatUnit,
    TimeOfDay? reminderTime,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
      categoryName: categoryName ?? this.categoryName,
      repeatType: repeatType ?? this.repeatType,
      customRepeatValue: customRepeatValue ?? this.customRepeatValue,
      customRepeatUnit: customRepeatUnit ?? this.customRepeatUnit,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'category': category.toString(),
      'categoryName': categoryName,
      'repeatType': repeatType,
      'customRepeatValue': customRepeatValue,
      'customRepeatUnit': customRepeatUnit,
      'reminderTime': reminderTime != null 
          ? '${reminderTime!.hour}:${reminderTime!.minute}' 
          : null,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    TimeOfDay? reminderTime;
    if (json['reminderTime'] != null) {
      final parts = json['reminderTime'].split(':');
      reminderTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }

    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      isCompleted: json['isCompleted'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      category: TaskCategory.values.firstWhere(
        (e) => e.toString() == json['category'],
        orElse: () => TaskCategory.today,
      ),
      categoryName: json['categoryName'] as String? ?? 'Genel',
      repeatType: json['repeatType'] as String? ?? 'Günlük',
      customRepeatValue: json['customRepeatValue'] as int?,
      customRepeatUnit: json['customRepeatUnit'] as String?,
      reminderTime: reminderTime,
    );
  }
}

enum TaskCategory {
  today,
  completed,
  habits,
}