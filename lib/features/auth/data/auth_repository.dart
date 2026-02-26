import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/user.dart';

part 'auth_repository.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepository(
    ref.watch(dioClientProvider),
    ref.watch(tokenStorageProvider),
  );
}

class AuthRepository {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  AuthRepository(this._dio, this._tokenStorage);

  Future<User> login(String email, String password) async {
    try {
      final response = await _dio.post('/login', data: {
        'email': email,
        'password': password,
      });
      
      final token = response.data['token'] as String;
      final userJson = response.data['user'] as Map<String, dynamic>;
      
      await _tokenStorage.saveToken(token, userJson['email']);
      
      return User.fromJson(userJson);
    } catch (e) {
      if (e is DioException && e.response?.data != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Failed to login. Please try again.');
    }
  }

  Future<User> register(String email, String password) async {
    try {
      final response = await _dio.post('/register', data: {
        'email': email,
        'password': password,
      });
      
      final token = response.data['token'] as String;
      final userJson = response.data['user'] as Map<String, dynamic>;
      
      await _tokenStorage.saveToken(token, userJson['email']);
      
      return User.fromJson(userJson);
    } catch (e) {
      if (e is DioException && e.response?.data != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Failed to register. Please try again.');
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clear();
  }

  Future<User?> checkAuthStatus() async {
    final token = await _tokenStorage.getToken();
    final email = await _tokenStorage.getUserEmail();
    
    if (token != null && email != null) {
      return User(email: email);
    }
    return null;
  }
}
