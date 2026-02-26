import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/dio_client.dart';
import '../domain/task.dart';

part 'task_repository.g.dart';

@riverpod
TaskRepository taskRepository(Ref ref) {
  return TaskRepository(ref.watch(dioClientProvider));
}

class TaskRepository {
  final Dio _dio;

  TaskRepository(this._dio);

  Future<List<Task>> getTasks() async {
    final response = await _dio.get('/tasks');
    final data = response.data['tasks'] as List;
    return data.map((e) => Task.fromJson(e)).toList();
  }

  Future<Task> createTask(Task task) async {
    final response = await _dio.post('/tasks', data: {
      'title': task.title,
      'description': task.description,
      'status': task.status,
      'dueDate': task.dueDate.toIso8601String(),
    });
    return Task.fromJson(response.data['task']);
  }

  Future<Task> updateTask(Task task) async {
    final response = await _dio.put('/tasks/${task.id}', data: {
      'title': task.title,
      'description': task.description,
      'status': task.status,
      'dueDate': task.dueDate.toIso8601String(),
    });
    return Task.fromJson(response.data['task']);
  }

  Future<void> deleteTask(String id) async {
    await _dio.delete('/tasks/$id');
  }
}
