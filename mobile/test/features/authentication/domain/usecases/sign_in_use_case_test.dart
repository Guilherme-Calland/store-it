import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';
import 'package:mobile/features/authentication/domain/failures/auth_failure.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:mobile/features/authentication/domain/usecases/sign_in.dart';

final class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  const login = 'guillermo';
  const password = '123456';
  const user = User(id: 'user-id', login: login);
  late SignInUseCase useCase;
  late SignInParams signInParams;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignInUseCase(repository);
    signInParams = SignInParams(login: login, password: password);
  });

  test('returns user when sign in succeeds', () async {
    // Arrange
    when(() => repository.signIn(login: login, password: password))
        .thenAnswer((_) async => const Right(user));

    // Act
    final result = await useCase(signInParams);

    // Assert
    expect(result, const Right(user));
    _verifySignInCalledOnce(repository, login: login, password: password);
  });

  test('returns failure when sign in fails', () async {
    // Arrange
    const failure = AuthFailure('Invalid credentials');
    when(() => repository.signIn(login: login, password: password))
        .thenAnswer((_) async => const Left(failure));

    // Act
    final result = await useCase(signInParams);

    // Assert
    expect(result, const Left(failure));
    _verifySignInCalledOnce(repository, login: login, password: password);
  });
}

void _verifySignInCalledOnce(
  MockAuthRepository repository, {
  required String login,
  required String password,
}) {
  verify(() => repository.signIn(login: login, password: password)).called(1);
  verifyNoMoreInteractions(repository);
}
