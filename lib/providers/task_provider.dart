import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task_model.dart';
import '../services/notification_service.dart';
import 'notification_provider.dart';

class TaskProvider with ChangeNotifier {
  List<TaskModel> _tasks = [];
  TaskCategory _selectedCategory = TaskCategory.today;
  bool _isLoading = false;
  NotificationProvider? _notificationProvider;

  List<TaskModel> get tasks => _tasks;
  TaskCategory get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;

  static const String _tasksKey = 'tasks_data';

  void setNotificationProvider(NotificationProvider notificationProvider) {
    _notificationProvider = notificationProvider;
  }

  List<TaskModel> get todayTasks => _tasks.where((task) => 
      task.category == TaskCategory.today && !task.isCompleted).toList();

  List<TaskModel> get completedTasks => _tasks.where((task) => 
      task.isCompleted).toList();

  List<TaskModel> get habitTasks => _tasks.where((task) => 
      task.category == TaskCategory.habits).toList();

  List<TaskModel> get filteredTasks {
    switch (_selectedCategory) {
      case TaskCategory.today:
        return todayTasks;
      case TaskCategory.completed:
        return completedTasks;
      case TaskCategory.habits:
        return habitTasks;
    }
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksData = prefs.getStringList(_tasksKey);
      
      if (tasksData != null) {
        _tasks = tasksData.map((taskString) {
          final taskJson = jsonDecode(taskString);
          return TaskModel.fromJson(taskJson);
        }).toList();
      }
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(TaskModel task) async {
    try {
      _tasks.add(task);
      await _saveTasks();
      notifyListeners();
      
      // Schedule notifications if reminder time is set (with error handling)
      if (task.reminderTime != null) {
        try {
          await NotificationService().scheduleTaskReminder(
            taskId: task.id,
            taskTitle: task.title,
            reminderTime: task.reminderTime!,
          );
          
          // Schedule end of day reminder for incomplete tasks
          await NotificationService().scheduleEndOfDayReminder(
            taskId: task.id,
            taskTitle: task.title,
          );
        } catch (notificationError) {
          debugPrint('Error scheduling notifications: $notificationError');
          // Continue without notifications if they fail
        }
      }
      
      // Schedule next occurrence for repeating tasks
      if (task.repeatType != 'Günlük' || task.customRepeatValue != null) {
        _scheduleNextOccurrence(task);
      }
    } catch (e) {
      debugPrint('Error adding task: $e');
      // Remove task if it was added but other operations failed
      _tasks.removeWhere((t) => t.id == task.id);
      notifyListeners();
      rethrow; // Re-throw to let UI handle the error
    }
  }

  Future<void> updateTask(TaskModel updatedTask) async {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      await _saveTasks();
      notifyListeners();
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      // Find the task to get its details before deletion
      final task = _tasks.firstWhere((task) => task.id == taskId);
      
      // Cancel any scheduled notifications for this task
      try {
        await NotificationService().cancelTaskNotifications(taskId);
      } catch (notificationError) {
        debugPrint('Error canceling notifications: $notificationError');
        // Continue with deletion even if notification cancellation fails
      }
      
      // Remove the task from the list
      _tasks.removeWhere((task) => task.id == taskId);
      await _saveTasks();
      notifyListeners();
      
      // Show deletion confirmation notification
      try {
        await NotificationService().showInstantNotification(
          title: 'Görev Silindi',
          body: '"${task.title}" görevi başarıyla silindi.',
        );
      } catch (notificationError) {
        debugPrint('Error showing deletion notification: $notificationError');
      }
    } catch (e) {
      debugPrint('Error deleting task: $e');
      rethrow; // Re-throw to let UI handle the error
    }
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      final oldTask = _tasks[index];
      _tasks[index] = _tasks[index].copyWith(
        isCompleted: !_tasks[index].isCompleted,
      );
      
      // Cancel notifications when task is completed
      if (_tasks[index].isCompleted) {
        await NotificationService().cancelTaskNotifications(taskId);
        
        // Show completion notification
        await NotificationService().showInstantNotification(
          title: 'Görev Tamamlandı! 🎉',
          body: 'Harika! "${_tasks[index].title}" görevini tamamladın!',
        );
      } else {
        // Reschedule notifications when task is marked as incomplete
        if (oldTask.reminderTime != null) {
          await NotificationService().scheduleTaskReminder(
            taskId: oldTask.id,
            taskTitle: oldTask.title,
            reminderTime: oldTask.reminderTime!,
          );
          
          await NotificationService().scheduleEndOfDayReminder(
            taskId: oldTask.id,
            taskTitle: oldTask.title,
          );
        }
      }
      
      await _saveTasks();
      notifyListeners();
    }
  }

  void setSelectedCategory(TaskCategory category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksData = _tasks.map((task) => jsonEncode(task.toJson())).toList();
      await prefs.setStringList(_tasksKey, tasksData);
    } catch (e) {
      debugPrint('Error saving tasks: $e');
    }
  }

  void _scheduleNextOccurrence(TaskModel task) {
    // This method would handle scheduling repeat tasks
    // For now, it's a placeholder for future implementation
    debugPrint('Scheduling next occurrence for task: ${task.title}');
    
    if (task.customRepeatValue != null && task.customRepeatUnit != null) {
      debugPrint('Custom repeat: Every ${task.customRepeatValue} ${task.customRepeatUnit}');
    } else {
      debugPrint('Standard repeat: ${task.repeatType}');
    }
  }
}