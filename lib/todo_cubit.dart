import 'dart:async';

import 'package:todo/async_state.dart';
import 'package:todo/todo.dart';
import 'package:todo/todo_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TodoCubit extends Cubit<AsyncState<List<Todo>>> {
  final TodoStorage _storage;
  TodoCubit(TodoStorage storage)
    : _storage = storage,
      super(const AsyncLoading<List<Todo>>()) {
    unawaited(_load());
  }
  int _nextId = 0;
  Future<void> _pendingWrite = Future<void>.value();

  Future<void> add(String title) async {
    if (state is! AsyncData<List<Todo>>) return;
    final value = title.trim();
    if (value.isEmpty) return;
    final todos = [..._todos, Todo(id: _nextId++, title: value)];
    emit(AsyncData(List.unmodifiable(todos)));
    await _save(todos);
  }

  Future<void> toggle(int id) async {
    if (state is! AsyncData<List<Todo>>) return;
    final todos = [
      for (final todo in _todos)
        if (todo.id == id) todo.copyWith(isDone: !todo.isDone) else todo,
    ];
    emit(AsyncData(List.unmodifiable(todos)));
    await _save(todos);
  }

  Future<void> remove(int id) async {
    if (state is! AsyncData<List<Todo>>) return;
    final todos = _todos.where((todo) => todo.id != id).toList();
    emit(AsyncData(List.unmodifiable(todos)));
    await _save(todos);
  }

  Future<void> _save(List<Todo> todos) {
    _pendingWrite = _pendingWrite
        .catchError((Object _) {})
        .then((_) => _storage.saveTodos(todos));
    return _pendingWrite;
  }

  List<Todo> get _todos => (state as AsyncData<List<Todo>>).value;

  Future<void> _load() async {
    try {
      final todos = await _storage.loadTodos();
      _nextId = todos.fold(
        0,
        (nextId, todo) => todo.id >= nextId ? todo.id + 1 : nextId,
      );
      emit(AsyncData(List.unmodifiable(todos)));
    } on Object catch (error) {
      emit(AsyncError(error));
    }
  }
}
