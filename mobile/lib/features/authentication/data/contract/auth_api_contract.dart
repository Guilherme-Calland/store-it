/// JSON keys and paths aligned with the Store it Quarkus API auth contract.
final class AuthApiContract {
  static const loginPath = '/api/v1/auth/login';
  static const registerPath = '/api/v1/auth/register';

  static const requestLogin = 'login';
  static const requestPassword = 'password';

  static const responseAccessToken = 'accessToken';
  static const responseUserId = 'userId';
  static const responseLogin = 'login';
  static const responseMessage = 'message';

  const AuthApiContract._();
}
