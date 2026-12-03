import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/use_case.dart';
import 'package:mobile/features/authentication/domain/failures/auth_failure.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

final class SignOutUseCase
    implements AsyncUseCase<NoParams, Either<AuthFailure, Unit>> {
  SignOutUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<AuthFailure, Unit>> call(NoParams params) {
    return _repository.signOut();
  }
}
