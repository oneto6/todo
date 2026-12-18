import 'dart:async';

import 'package:todo/async_state.dart';
import 'package:todo/todo.dart';
import 'package:todo/todo_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum TodoSelection { all, completed, incomplete }

class TodoPageCubitState {
  final List<Todo> todos;
  final TodoSelection selection;

  new(this.todos, this.selection);
}

class TodoPageCubit extends Cubit<AsyncState<TodoPageCubitState>> {
  final TodoCubit todoCubit;
  late final StreamSubscription _subscription;

  TodoPageCubit(this.todoCubit) : super(AsyncLoading()) {
    _subscription = todoCubit.stream.listen(_syncState);
    _syncState(todoCubit.state);
  }

  void select(TodoSelection selection) {
    final c = todoCubit.state;
    if (c is! AsyncData<List<Todo>>) return;
    List<Todo> todos;
    switch (selection) {
      case TodoSelection.all:
        todos = c.value;
      case TodoSelection.completed:
        todos = [];
        for (var t in c.value) {
          if (!t.isDone) continue;
          todos.add(t);
        }
      case TodoSelection.incomplete:
        todos = [];
        for (var t in c.value) {
          if (t.isDone) continue;
          todos.add(t);
        }
    }
    emit(AsyncData(TodoPageCubitState(todos, selection)));
  }

  void _syncState(AsyncState<List<Todo>> state) {
    switch (state) {
      case AsyncLoading<List<Todo>>():
        emit(AsyncLoading());
      case AsyncData<List<Todo>>(:final value):
        emit(AsyncData(.new(value, .all)));
      case AsyncError<List<Todo>>(:var error):
        emit(AsyncError(error));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
