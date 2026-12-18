import 'package:flutter/widgets.dart';

@immutable
class Todo {
  const Todo({required this.id, required this.title, this.isDone = false});

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'] as int,
    title: json['title'] as String,
    isDone: json['isDone'] as bool? ?? false,
  );

  final int id;
  final String title;
  final bool isDone;

  Map<String, Object> toJson() => {'id': id, 'title': title, 'isDone': isDone};

  Todo copyWith({bool? isDone}) =>
      Todo(id: id, title: title, isDone: isDone ?? this.isDone);
}
