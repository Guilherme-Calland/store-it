import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/use_case.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';
import 'package:mobile/features/authentication/domain/failures/auth_failure.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

final class SignUpParams {
  const SignUpParams({required this.login, required this.password});

  final String login;
  final String password;
}

final class SignUpUseCase
    implements AsyncUseCase<SignUpParams, Either<AuthFailure, User>> {
  SignUpUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<AuthFailure, User>> call(SignUpParams params) {
    return _repository.signUp(login: params.login, password: params.password);
  }
}
