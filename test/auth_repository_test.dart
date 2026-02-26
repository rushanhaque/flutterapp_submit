import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:dio/dio.dart';
import 'package:mockito/annotations.dart';
import 'package:task_manager/features/auth/data/auth_repository.dart';
import 'package:task_manager/core/storage/token_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

@GenerateMocks([Dio, TokenStorage, FlutterSecureStorage])
import 'auth_repository_test.mocks.dart';

void main() {
  late AuthRepository authRepository;
  late MockDio mockDio;
  late MockTokenStorage mockTokenStorage;

  setUp(() {
    mockDio = MockDio();
    mockTokenStorage = MockTokenStorage();
    authRepository = AuthRepository(mockDio, mockTokenStorage);
  });

  group('AuthRepository', () {
    test('login returns User on success', () async {
      // Arrange
      final responseData = {
        'token': 'test_token',
        'user': {'email': 'test@example.com'}
      };
      
      when(mockDio.post('/login', data: anyNamed('data')))
          .thenAnswer((_) async => Response(
                requestOptions: RequestOptions(path: '/login'),
                statusCode: 200,
                data: responseData,
              ));
              
      when(mockTokenStorage.saveToken(any, any))
          .thenAnswer((_) async => Future.value());

      // Act
      final user = await authRepository.login('test@example.com', 'password123');

      // Assert
      expect(user.email, 'test@example.com');
      verify(mockTokenStorage.saveToken('test_token', 'test@example.com')).called(1);
    });

    test('login throws exception on failure', () async {
      // Arrange
      when(mockDio.post('/login', data: anyNamed('data')))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: '/login'),
            response: Response(
              requestOptions: RequestOptions(path: '/login'),
              statusCode: 400,
              data: {'message': 'Invalid credentials'},
            ),
          ));

      // Act & Assert
      expect(
        () => authRepository.login('test@example.com', 'wrong'),
        throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains('Invalid credentials'))),
      );
    });
  });
}
