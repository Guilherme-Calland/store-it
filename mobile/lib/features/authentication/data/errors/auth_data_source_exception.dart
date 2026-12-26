final class AuthDataSourceException implements Exception {
  const AuthDataSourceException(this.message);

  final String message;

  @override
  String toString() => message;
}
