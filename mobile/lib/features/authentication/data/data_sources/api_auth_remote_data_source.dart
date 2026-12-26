import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:mobile/features/authentication/data/contract/auth_api_contract.dart';
import 'package:mobile/features/authentication/data/data_sources/auth_remote_data_source.dart';
import 'package:mobile/features/authentication/data/dtos/auth_user_dto.dart';
import 'package:mobile/features/authentication/data/errors/auth_data_source_exception.dart';
import 'package:mobile/features/authentication/data/session/auth_session_storage.dart';

final class ApiAuthRemoteDataSource implements AuthRemoteDataSource {
  ApiAuthRemoteDataSource({
    required String baseUrl,
    http.Client? httpClient,
    AuthSessionStorage? sessionStorage,
  }) : _baseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), ''),
       _httpClient = httpClient ?? http.Client(),
       _sessionStorage = sessionStorage ?? AuthSessionStorage();

  final String _baseUrl;
  final http.Client _httpClient;
  final AuthSessionStorage _sessionStorage;

  @override
  Future<AuthUserDTO> signIn({
    required String login,
    required String password,
  }) {
    return _authenticate(
      path: AuthApiContract.loginPath,
      login: login,
      password: password,
      failureLabel: 'Login failed',
    );
  }

  @override
  Future<AuthUserDTO> signUp({
    required String login,
    required String password,
  }) {
    return _authenticate(
      path: AuthApiContract.registerPath,
      login: login,
      password: password,
      failureLabel: 'Register failed',
    );
  }

  @override
  Future<void> signOut() async {
    _sessionStorage.clear();
  }

  @override
  Future<AuthUserDTO?> currentUser() async {
    return _sessionStorage.currentUser();
  }

  Future<AuthUserDTO> _authenticate({
    required String path,
    required String login,
    required String password,
    required String failureLabel,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final response = await _httpClient.post(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        AuthApiContract.requestLogin: login,
        AuthApiContract.requestPassword: password,
      }),
    );

    final body = _decodeBody(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthDataSourceException(_readErrorMessage(body, failureLabel));
    }

    final user = _sessionFromBody(body);
    final accessToken = body[AuthApiContract.responseAccessToken];
    if (accessToken is! String || accessToken.isEmpty) {
      throw AuthDataSourceException(
        '$failureLabel: no ${AuthApiContract.responseAccessToken} in response',
      );
    }

    _sessionStorage.save(user: user, accessToken: accessToken);
    return user;
  }

  Map<String, dynamic> _decodeBody(String raw) {
    if (raw.isEmpty) {
      return const {};
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      return const {};
    }

    return const {};
  }

  String _readErrorMessage(Map<String, dynamic> body, String fallback) {
    final message = body[AuthApiContract.responseMessage];
    if (message is String && message.isNotEmpty) {
      return message;
    }

    return fallback;
  }

  AuthUserDTO _sessionFromBody(Map<String, dynamic> body) {
    final userId = body[AuthApiContract.responseUserId];
    final login = body[AuthApiContract.responseLogin];
    if (userId is! String || userId.isEmpty) {
      throw AuthDataSourceException('Auth response missing user id');
    }
    if (login is! String || login.isEmpty) {
      throw AuthDataSourceException('Auth response missing login');
    }

    return AuthUserDTO(id: userId, login: login);
  }
}
