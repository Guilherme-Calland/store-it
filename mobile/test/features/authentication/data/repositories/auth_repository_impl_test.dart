import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/authentication/data/data_sources/auth_remote_data_source.dart';
import 'package:mobile/features/authentication/data/errors/auth_data_source_exception.dart';
import 'package:mobile/features/authentication/data/dtos/auth_user_dto.dart';
import 'package:mobile/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';
import 'package:mobile/features/authentication/domain/failures/auth_failure.dart';

final class MockAuthRemoteDataSource extends Mock
    implements AuthRemoteDataSource {}

void main() {
  late MockAuthRemoteDataSource remote;
  late AuthRepositoryImpl repository;

  const login = 'guillermo';
  const password = '123456';
  const dto = AuthUserDTO(id: 'user-id', login: login);
  const user = User(id: 'user-id', login: login);

  setUp(() {
    remote = MockAuthRemoteDataSource();
    repository = AuthRepositoryImpl(remote);
  });

  group('signIn', () {
    test('returns user when sign in succeeds', () async {
      // Arrange
      when(() => remote.signIn(login: login, password: password))
          .thenAnswer((_) async => dto);

      // Act
      final result = await repository.signIn(login: login, password: password);

      // Assert
      expect(result, Right<AuthFailure, User>(user));
      _verifySignInCalledOnce(remote, login: login, password: password);
    });

    test('returns failure when sign in fails', () async {
      // Arrange
      when(() => remote.signIn(login: login, password: password))
          .thenThrow(const AuthDataSourceException('Invalid credentials'));

      // Act
      final result = await repository.signIn(login: login, password: password);

      // Assert
      expect(
        result,
        const Left<AuthFailure, User>(AuthFailure('Invalid credentials')),
      );
      _verifySignInCalledOnce(remote, login: login, password: password);
    });
  });

  group('signUp', () {
    test('returns user when sign up succeeds', () async {
      // Arrange
      when(() => remote.signUp(login: login, password: password))
          .thenAnswer((_) async => dto);

      // Act
      final result = await repository.signUp(login: login, password: password);

      // Assert
      expect(result, Right<AuthFailure, User>(user));
      _verifySignUpCalledOnce(remote, login: login, password: password);
    });

    test('returns failure when sign up fails', () async {
      // Arrange
      when(() => remote.signUp(login: login, password: password))
          .thenThrow(const AuthDataSourceException('Email already in use'));

      // Act
      final result = await repository.signUp(login: login, password: password);

      // Assert
      expect(
        result,
        const Left<AuthFailure, User>(AuthFailure('Email already in use')),
      );
      _verifySignUpCalledOnce(remote, login: login, password: password);
    });
  });

  group('signOut', () {
    test('returns unit when sign out succeeds', () async {
      // Arrange
      when(() => remote.signOut()).thenAnswer((_) async {});

      // Act
      final result = await repository.signOut();

      // Assert
      expect(result, const Right(unit));
      _verifySignOutCalledOnce(remote);
    });

    test('returns failure when sign out fails', () async {
      // Arrange
      when(() => remote.signOut())
          .thenThrow(const AuthDataSourceException('Could not sign out'));

      // Act
      final result = await repository.signOut();

      // Assert
      expect(
        result,
        const Left<AuthFailure, Unit>(AuthFailure('Could not sign out')),
      );
      _verifySignOutCalledOnce(remote);
    });
  });

  group('currentUser', () {
    test('returns some user when session exists', () async {
      // Arrange
      when(() => remote.currentUser()).thenAnswer((_) async => dto);

      // Act
      final result = await repository.currentUser();

      // Assert
      expect(result, const Some(user));
      _verifyCurrentUserCalledOnce(remote);
    });

    test('returns none when session is absent', () async {
      // Arrange
      when(() => remote.currentUser()).thenAnswer((_) async => null);

      // Act
      final result = await repository.currentUser();

      // Assert
      expect(result, const None());
      _verifyCurrentUserCalledOnce(remote);
    });
  });
}

void _verifySignInCalledOnce(
  MockAuthRemoteDataSource remote, {
  required String login,
  required String password,
}) {
  verify(() => remote.signIn(login: login, password: password)).called(1);
  verifyNoMoreInteractions(remote);
}

void _verifySignUpCalledOnce(
  MockAuthRemoteDataSource remote, {
  required String login,
  required String password,
}) {
  verify(() => remote.signUp(login: login, password: password)).called(1);
  verifyNoMoreInteractions(remote);
}

void _verifySignOutCalledOnce(MockAuthRemoteDataSource remote) {
  verify(() => remote.signOut()).called(1);
  verifyNoMoreInteractions(remote);
}

void _verifyCurrentUserCalledOnce(MockAuthRemoteDataSource remote) {
  verify(() => remote.currentUser()).called(1);
  verifyNoMoreInteractions(remote);
}
