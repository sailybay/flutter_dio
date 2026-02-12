import 'package:flutter_dio/features/todo/domain/entities/todo.dart';

abstract class TodoRepository {
  Future<Todo?> getTodoById(int id);
}
