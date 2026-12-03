import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/use_case.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:mobile/features/authentication/domain/usecases/get_current_user.dart';

final class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  const user = User(id: 'user-id', login: 'guillermo');
  late GetCurrentUserUseCase useCase;
  late NoParams noParams;

  setUp(() {
    repository = MockAuthRepository();
    useCase = GetCurrentUserUseCase(repository);
    noParams = const NoParams();
  });

  test('returns some user when session exists', () async {
    // Arrange
    when(() => repository.currentUser())
        .thenAnswer((_) async => const Some(user));

    // Act
    final result = await useCase(noParams);

    // Assert
    expect(result, const Some(user));
    _verifyCurrentUserCalledOnce(repository);
  });

  test('returns none when session is absent', () async {
    // Arrange
    when(() => repository.currentUser()).thenAnswer((_) async => const None());

    // Act
    final result = await useCase(noParams);

    // Assert
    expect(result, const None());
    _verifyCurrentUserCalledOnce(repository);
  });
}

void _verifyCurrentUserCalledOnce(MockAuthRepository repository) {
  verify(() => repository.currentUser()).called(1);
  verifyNoMoreInteractions(repository);
}
