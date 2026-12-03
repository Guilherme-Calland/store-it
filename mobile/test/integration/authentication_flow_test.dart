@Tags(['integration', 'supabase'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/config/supabase_config.dart';
import 'package:mobile/core/config/supabase_integration_config.dart';
import 'package:mobile/core/supabase/supabase_bootstrap.dart';
import 'package:mobile/features/authentication/data/data_sources/supabase_auth_remote_data_source.dart';
import 'package:mobile/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';

/// Live Supabase auth flow (no UI). Run:
///
/// ```bash
/// flutter test test/integration --dart-define-from-file=dart_defines.json
/// ```
///
/// Turn off **Confirm email** in Supabase Auth for local runs.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  if (!SupabaseIntegrationConfig.isConfigured) {
    return;
  }

  late AuthRepositoryImpl repository;
  late String login;

  const password = '123456';

  setUpAll(() async {
    SupabaseConfig.ensureConfigured();
    await SupabaseBootstrap.initialize();
    repository = AuthRepositoryImpl(
      SupabaseAuthRemoteDataSource(SupabaseBootstrap.client),
    );
  });

  setUp(() {
    login = 'integration-${DateTime.now().millisecondsSinceEpoch}@example.com';
  });

  tearDown(() async {
    final current = await repository.currentUser();
    if (current case Some()) {
      await repository.signOut();
    }
  });

  Future<void> ensureSignedUp() async {
    final result = await repository.signUp(login: login, password: password);
    expect(
      result.isRight(),
      true,
      reason: result.fold((f) => f.message, (_) => ''),
    );
  }

  test('sign up returns a user', () async {
    // Act
    final result = await repository.signUp(login: login, password: password);

    // Assert
    result.fold(
      (failure) => fail('expected sign up to succeed: ${failure.message}'),
      (user) {
        expect(user.login, login);
        expect(user.id, isNotEmpty);
      },
    );
  });

  test('sign in returns a user after sign up', () async {
    // Arrange
    await ensureSignedUp();
    await repository.signOut();

    // Act
    final result = await repository.signIn(login: login, password: password);

    // Assert
    result.fold(
      (failure) => fail('expected sign in to succeed: ${failure.message}'),
      (user) {
        expect(user.login, login);
        expect(user.id, isNotEmpty);
      },
    );
  });

  test('current user is some after sign in and none after sign out', () async {
    // Arrange
    await ensureSignedUp();
    final signIn = await repository.signIn(login: login, password: password);
    expect(
      signIn.isRight(),
      true,
      reason: signIn.fold((f) => f.message, (_) => ''),
    );

    // Act
    final whileSignedIn = await repository.currentUser();
    final signOut = await repository.signOut();
    final whileSignedOut = await repository.currentUser();

    // Assert
    expect(signOut.isRight(), true);
    expect(whileSignedIn, isA<Some<User>>());
    whileSignedIn.fold(
      () => fail('expected a signed-in user'),
      (user) => expect(user.login, login),
    );
    expect(whileSignedOut, const None());
  });
}
