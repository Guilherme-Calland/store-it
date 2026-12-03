final class AuthFailure {
  const AuthFailure(this.message);

  final String message;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthFailure && other.message == message;
  }

  @override
  int get hashCode => message.hashCode;
}
