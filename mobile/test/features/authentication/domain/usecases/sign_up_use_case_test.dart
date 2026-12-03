import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';
import 'package:mobile/features/authentication/domain/failures/auth_failure.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:mobile/features/authentication/domain/usecases/sign_up.dart';

final class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  const login = 'guillermo';
  const password = '123456';
  const user = User(id: 'user-id', login: login);
  late SignUpUseCase useCase;
  late SignUpParams signUpParams;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignUpUseCase(repository);
    signUpParams = SignUpParams(login: login, password: password);
  });

  test('returns user when sign up succeeds', () async {
    // Arrange
    when(() => repository.signUp(login: login, password: password))
        .thenAnswer((_) async => const Right(user));

    // Act
    final result = await useCase(signUpParams);

    // Assert
    expect(result, const Right(user));
    _verifySignUpCalledOnce(repository, login: login, password: password);
  });

  test('returns failure when sign up fails', () async {
    // Arrange
    const failure = AuthFailure('Email already in use');
    when(() => repository.signUp(login: login, password: password))
        .thenAnswer((_) async => const Left(failure));

    // Act
    final result = await useCase(signUpParams);

    // Assert
    expect(result, const Left(failure));
    _verifySignUpCalledOnce(repository, login: login, password: password);
  });
}

void _verifySignUpCalledOnce(
  MockAuthRepository repository, {
  required String login,
  required String password,
}) {
  verify(() => repository.signUp(login: login, password: password)).called(1);
  verifyNoMoreInteractions(repository);
}
