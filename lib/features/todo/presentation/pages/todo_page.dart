import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dio/core/network/api_service.dart';
import 'package:flutter_dio/features/todo/data/repositories/todo_repository_impl.dart';
import 'package:flutter_dio/features/todo/domain/entities/todo.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final apiService = ApiService();
  late final TodoRepositoryImpl repository;
  late CancelToken cancelToken;

  Todo? todo;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    repository = TodoRepositoryImpl(apiService: apiService);
    cancelToken = CancelToken();
  }

  @override
  void dispose() {
    cancelToken.cancel();
    super.dispose();
  }

  void fetchTodo() async {
    setState(() => loading = true);
    final result = await repository.getTodoById(1);
    setState(() {
      todo = result;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dio Todo Example')),
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : todo == null
            ? ElevatedButton(
                onPressed: fetchTodo,
                child: const Text('Загрузить Todo'),
              )
            : Text(
                'ID: ${todo!.id}\nTitle: ${todo!.title}\nCompleted: ${todo!.completed}',
              ),
      ),
    );
  }
}
