import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/use_case.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';
import 'package:mobile/features/authentication/domain/failures/auth_failure.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

final class SignInParams {
  const SignInParams({required this.login, required this.password});

  final String login;
  final String password;
}

final class SignInUseCase
    implements AsyncUseCase<SignInParams, Either<AuthFailure, User>> {
  SignInUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<AuthFailure, User>> call(SignInParams params) {
    return _repository.signIn(login: params.login, password: params.password);
  }
}
