import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:checkme/models/todo.dart';
import 'package:checkme/models/category.dart';
import 'package:checkme/models/user.dart';

class StorageKeys {
  static const String todos = 'todos';
  static const String categories = 'categories';
  static const String currentUser = 'current_user';
}

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  // Todos
  Future<List<Todo>> loadTodos() async {
    final prefs = await _prefs;
    final jsonString = prefs.getString(StorageKeys.todos);
    if (jsonString == null || jsonString.isEmpty) return [];
    final List<dynamic> list = json.decode(jsonString) as List<dynamic>;
    return list.map((e) => Todo.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveTodos(List<Todo> todos) async {
    final prefs = await _prefs;
    final list = todos.map((t) => t.toJson()).toList();
    await prefs.setString(StorageKeys.todos, json.encode(list));
  }

  Future<void> clearTodos() async {
    final prefs = await _prefs;
    await prefs.remove(StorageKeys.todos);
  }

  // Categories
  Future<List<Category>> loadCategories() async {
    final prefs = await _prefs;
    final jsonString = prefs.getString(StorageKeys.categories);
    if (jsonString == null || jsonString.isEmpty) return [];
    final List<dynamic> list = json.decode(jsonString) as List<dynamic>;
    return list.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveCategories(List<Category> categories) async {
    final prefs = await _prefs;
    final list = categories.map((c) => c.toJson()).toList();
    await prefs.setString(StorageKeys.categories, json.encode(list));
  }

  Future<void> clearCategories() async {
    final prefs = await _prefs;
    await prefs.remove(StorageKeys.categories);
  }

  // User
  Future<User?> loadCurrentUser() async {
    final prefs = await _prefs;
    final jsonString = prefs.getString(StorageKeys.currentUser);
    if (jsonString == null || jsonString.isEmpty) return null;
    final map = json.decode(jsonString) as Map<String, dynamic>;
    return User.fromJson(map);
  }

  Future<void> saveCurrentUser(User? user) async {
    final prefs = await _prefs;
    if (user == null) {
      await prefs.remove(StorageKeys.currentUser);
      return;
    }
    await prefs.setString(StorageKeys.currentUser, json.encode(user.toJson()));
  }
}


