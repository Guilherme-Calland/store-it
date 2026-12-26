@Tags(['integration', 'api'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/config/api_config.dart';
import 'package:mobile/core/config/api_integration_config.dart';
import 'package:mobile/features/authentication/data/data_sources/api_auth_remote_data_source.dart';
import 'package:mobile/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/authentication/data/session/auth_session_storage.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';

/// Live Render API auth flow (no UI). Run:
///
/// ```bash
/// flutter test test/integration --dart-define-from-file=dart_defines.json
/// ```
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  if (!ApiIntegrationConfig.isConfigured) {
    return;
  }

  late AuthRepositoryImpl repository;
  late String login;
  late AuthSessionStorage sessionStorage;

  const password = '123456';

  setUpAll(() {
    ApiConfig.ensureConfigured();
    sessionStorage = AuthSessionStorage();
    repository = AuthRepositoryImpl(
      ApiAuthRemoteDataSource(
        baseUrl: ApiConfig.baseUrl,
        sessionStorage: sessionStorage,
      ),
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

  Future<void> ensureRegistered() async {
    final result = await repository.signUp(login: login, password: password);
    expect(
      result.isRight(),
      true,
      reason: result.fold((f) => f.message, (_) => ''),
    );
  }

  test('register returns a user', () async {
    final result = await repository.signUp(login: login, password: password);

    result.fold(
      (failure) => fail('expected register to succeed: ${failure.message}'),
      (user) {
        expect(user.login, login);
        expect(user.id, isNotEmpty);
      },
    );
  });

  test('login returns a user after register', () async {
    await ensureRegistered();
    await repository.signOut();

    final result = await repository.signIn(login: login, password: password);

    result.fold(
      (failure) => fail('expected login to succeed: ${failure.message}'),
      (user) {
        expect(user.login, login);
        expect(user.id, isNotEmpty);
      },
    );
  });

  test('current user is some after login and none after sign out', () async {
    await ensureRegistered();
    final signIn = await repository.signIn(login: login, password: password);
    expect(
      signIn.isRight(),
      true,
      reason: signIn.fold((f) => f.message, (_) => ''),
    );

    final whileSignedIn = await repository.currentUser();
    final signOut = await repository.signOut();
    final whileSignedOut = await repository.currentUser();

    expect(signOut.isRight(), true);
    expect(whileSignedIn, isA<Some<User>>());
    whileSignedIn.fold(
      () => fail('expected a signed-in user'),
      (user) => expect(user.login, login),
    );
    expect(whileSignedOut, const None());
  });
}
