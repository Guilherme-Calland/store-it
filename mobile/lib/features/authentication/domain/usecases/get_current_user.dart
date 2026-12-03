import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/use_case.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

final class GetCurrentUserUseCase
    implements AsyncUseCase<NoParams, Option<User>> {
  GetCurrentUserUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Option<User>> call(NoParams params) {
    return _repository.currentUser();
  }
}
