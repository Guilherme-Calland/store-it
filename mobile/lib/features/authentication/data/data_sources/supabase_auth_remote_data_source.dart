import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mobile/features/authentication/data/data_sources/auth_remote_data_source.dart';
import 'package:mobile/features/authentication/data/dtos/auth_user_dto.dart';

final class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  SupabaseAuthRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<AuthUserDTO> signIn({
    required String login,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: login,
      password: password,
    );

    return _requireUser(response.user, 'Sign in did not return a user');
  }

  @override
  Future<AuthUserDTO> signUp({
    required String login,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: login,
      password: password,
    );

    return _requireUser(response.user, 'Sign up did not return a user');
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<AuthUserDTO?> currentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return null;
    }

    return _mapUser(user);
  }

  AuthUserDTO _requireUser(User? user, String message) {
    if (user == null) {
      throw AuthException(message);
    }

    return _mapUser(user);
  }

  AuthUserDTO _mapUser(User user) {
    final login = user.email;
    if (login == null || login.isEmpty) {
      throw AuthException('User has no email');
    }

    return AuthUserDTO(id: user.id, login: login);
  }
}
