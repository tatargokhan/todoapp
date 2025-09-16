import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationProvider with ChangeNotifier {
  bool _notificationsEnabled = true;
  bool _taskRemindersEnabled = true;
  bool _completionNotificationsEnabled = true;
  bool _endOfDayRemindersEnabled = true;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get taskRemindersEnabled => _taskRemindersEnabled;
  bool get completionNotificationsEnabled => _completionNotificationsEnabled;
  bool get endOfDayRemindersEnabled => _endOfDayRemindersEnabled;

  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _taskRemindersEnabledKey = 'task_reminders_enabled';
  static const String _completionNotificationsEnabledKey = 'completion_notifications_enabled';
  static const String _endOfDayRemindersEnabledKey = 'end_of_day_reminders_enabled';

  Future<void> loadNotificationSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _notificationsEnabled = prefs.getBool(_notificationsEnabledKey) ?? true;
      _taskRemindersEnabled = prefs.getBool(_taskRemindersEnabledKey) ?? true;
      _completionNotificationsEnabled = prefs.getBool(_completionNotificationsEnabledKey) ?? true;
      _endOfDayRemindersEnabled = prefs.getBool(_endOfDayRemindersEnabledKey) ?? true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading notification settings: $e');
    }
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    try {
      _notificationsEnabled = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_notificationsEnabledKey, enabled);
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving notifications enabled setting: $e');
    }
  }

  Future<void> setTaskRemindersEnabled(bool enabled) async {
    try {
      _taskRemindersEnabled = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_taskRemindersEnabledKey, enabled);
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving task reminders enabled setting: $e');
    }
  }

  Future<void> setCompletionNotificationsEnabled(bool enabled) async {
    try {
      _completionNotificationsEnabled = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_completionNotificationsEnabledKey, enabled);
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving completion notifications enabled setting: $e');
    }
  }

  Future<void> setEndOfDayRemindersEnabled(bool enabled) async {
    try {
      _endOfDayRemindersEnabled = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_endOfDayRemindersEnabledKey, enabled);
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving end of day reminders enabled setting: $e');
    }
  }
}