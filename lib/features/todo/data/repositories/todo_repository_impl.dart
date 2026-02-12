import 'package:flutter_dio/core/network/api_service.dart';
import 'package:flutter_dio/features/todo/domain/entities/todo.dart';
import 'package:flutter_dio/features/todo/domain/repositories/todo_repository.dart';
import 'package:flutter_dio/features/todo/data/models/todo_model.dart';

class TodoRepositoryImpl implements TodoRepository {
  final ApiService apiService;

  TodoRepositoryImpl({required this.apiService});

  @override
  Future<Todo?> getTodoById(int id) async {
    final response = await apiService.get('/todos/$id');
    if (response != null && response.data != null) {
      return TodoModel.fromJson(response.data);
    }
    return null;
  }
}
