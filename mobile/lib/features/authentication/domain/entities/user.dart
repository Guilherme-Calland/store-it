final class User {
  const User({required this.id, required this.login});

  final String id;
  final String login;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is User && other.id == id && other.login == login;
  }

  @override
  int get hashCode => Object.hash(id, login);
}
