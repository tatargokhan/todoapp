import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get hasUser => _user != null;

  static const String _userKey = 'user_data';

  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString(_userKey);
      
      if (userData != null) {
        final userJson = jsonDecode(userData);
        _user = UserModel.fromJson(userJson);
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveUser(String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = UserModel(
        name: name,
        lastAccessed: DateTime.now(),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(_user!.toJson()));
    } catch (e) {
      debugPrint('Error saving user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      _user = null;
    } catch (e) {
      debugPrint('Error clearing user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateLastAccessed() {
    if (_user != null) {
      _user = _user!.copyWith(lastAccessed: DateTime.now());
      notifyListeners();
      _saveCurrentUser();
    }
  }

  Future<void> _saveCurrentUser() async {
    if (_user != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userKey, jsonEncode(_user!.toJson()));
      } catch (e) {
        debugPrint('Error saving current user: $e');
      }
    }
  }
}