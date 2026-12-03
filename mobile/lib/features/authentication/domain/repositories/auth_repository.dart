import 'package:fpdart/fpdart.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';
import 'package:mobile/features/authentication/domain/failures/auth_failure.dart';

abstract class AuthRepository {
  Future<Either<AuthFailure, User>> signIn({
    required String login,
    required String password,
  });

  Future<Either<AuthFailure, User>> signUp({
    required String login,
    required String password,
  });

  Future<Either<AuthFailure, Unit>> signOut();

  Future<Option<User>> currentUser();
}
