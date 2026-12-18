import 'dart:async';
import 'dart:convert';

import 'package:todo/todo.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _todosStorageKey = 'todos';

abstract interface class TodoStorage {
  Future<List<Todo>> loadTodos();
  Future<void> saveTodos(List<Todo> todos);
}

class PreferencesTodoStorage implements TodoStorage {
  PreferencesTodoStorage(this._preferences);

  final SharedPreferencesAsync _preferences;

  @override
  Future<List<Todo>> loadTodos() async {
    final encoded = await _preferences.getString(_todosStorageKey);
    if (encoded == null) return const [];
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Todo.fromJson)
          .toList();
    } on FormatException {
      return const [];
    }
  }

  @override
  Future<void> saveTodos(List<Todo> todos) {
    final encoded = jsonEncode(todos.map((todo) => todo.toJson()).toList());
    return _preferences.setString(_todosStorageKey, encoded);
  }
}
