import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/use_case.dart';
import 'package:mobile/features/authentication/domain/failures/auth_failure.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:mobile/features/authentication/domain/usecases/sign_out.dart';

final class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignOutUseCase useCase;
  late NoParams noParams;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignOutUseCase(repository);
    noParams = const NoParams();
  });

  test('returns unit when sign out succeeds', () async {
    // Arrange
    when(() => repository.signOut()).thenAnswer((_) async => const Right(unit));

    // Act
    final result = await useCase(noParams);

    // Assert
    expect(result, const Right(unit));
    _verifySignOutCalledOnce(repository);
  });

  test('returns failure when sign out fails', () async {
    // Arrange
    const failure = AuthFailure('Could not sign out');
    when(() => repository.signOut())
        .thenAnswer((_) async => const Left(failure));

    // Act
    final result = await useCase(noParams);

    // Assert
    expect(result, const Left(failure));
    _verifySignOutCalledOnce(repository);
  });
}

void _verifySignOutCalledOnce(MockAuthRepository repository) {
  verify(() => repository.signOut()).called(1);
  verifyNoMoreInteractions(repository);
}
