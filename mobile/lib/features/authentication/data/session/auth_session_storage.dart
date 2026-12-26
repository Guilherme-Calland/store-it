import 'package:mobile/features/authentication/data/dtos/auth_user_dto.dart';

/// In-memory session after login/register via the Render API.
final class AuthSessionStorage {
  AuthSessionStorage();

  AuthUserDTO? _user;
  String? _accessToken;

  String? get accessToken => _accessToken;

  void save({required AuthUserDTO user, required String accessToken}) {
    _user = user;
    _accessToken = accessToken;
  }

  void clear() {
    _user = null;
    _accessToken = null;
  }

  AuthUserDTO? currentUser() => _user;
}
