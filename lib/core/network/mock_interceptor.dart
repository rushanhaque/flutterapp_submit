import 'dart:convert';
import 'package:dio/dio.dart';

class MockInterceptor extends Interceptor {
  static final List<Map<String, dynamic>> _mockTasks = [
    {
      'id': '1',
      'title': 'Design App UI',
      'description': 'Create wireframes and final mockups for the application.',
      'status': 'completed',
      'dueDate': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    },
    {
      'id': '2',
      'title': 'Setup Authentication',
      'description': 'Implement JWT based login and signup flows.',
      'status': 'in_progress',
      'dueDate': DateTime.now().add(const Duration(days: 2)).toIso8601String(),
    },
    {
      'id': '3',
      'title': 'API Integration',
      'description': 'Connect flutter frontend to our mock backend system.',
      'status': 'pending',
      'dueDate': DateTime.now().add(const Duration(days: 4)).toIso8601String(),
    },
  ];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1000));

    final path = options.path;

    if (path.endsWith('/login') || path.endsWith('/register')) {
      final data = options.data;
      if (data is Map && data.containsKey('email') && data.containsKey('password')) {
        if (data['password'].toString().length >= 6) {
          return handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'token': 'mock_jwt_token_12345', 'user': {'email': data['email']}},
            ),
          );
        } else {
          return handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: 400, data: {'message': 'Password too short'}),
              type: DioExceptionType.badResponse,
            ),
          );
        }
      }
    }

    if (path.endsWith('/tasks')) {
      if (options.method == 'GET') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {'tasks': _mockTasks},
          ),
        );
      } else if (options.method == 'POST') {
        final data = options.data as Map<String, dynamic>;
        final newTask = {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'title': data['title'],
          'description': data['description'],
          'status': data['status'] ?? 'pending',
          'dueDate': data['dueDate'],
        };
        _mockTasks.add(newTask);
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 201,
            data: {'task': newTask},
          ),
        );
      }
    }

    if (path.contains('/tasks/')) {
      final id = path.split('/').last;
      final taskIndex = _mockTasks.indexWhere((task) => task['id'] == id);

      if (taskIndex == -1) {
        return handler.reject(
          DioException(
            requestOptions: options,
            response: Response(requestOptions: options, statusCode: 404, data: {'message': 'Task not found'}),
            type: DioExceptionType.badResponse,
          ),
        );
      }

      if (options.method == 'PUT') {
        final data = options.data as Map<String, dynamic>;
        _mockTasks[taskIndex] = {
          ..._mockTasks[taskIndex],
          ...data,
          'id': id, // Ensure ID isn't modified
        };
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {'task': _mockTasks[taskIndex]},
          ),
        );
      } else if (options.method == 'DELETE') {
        _mockTasks.removeAt(taskIndex);
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {'message': 'Deleted successfully'},
          ),
        );
      }
    }

    return super.onRequest(options, handler);
  }
}
