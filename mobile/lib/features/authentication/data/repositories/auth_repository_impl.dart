import 'package:fpdart/fpdart.dart';

import 'package:mobile/features/authentication/data/data_sources/auth_remote_data_source.dart';
import 'package:mobile/features/authentication/data/errors/auth_data_source_exception.dart';
import 'package:mobile/features/authentication/data/dtos/auth_user_dto.dart';
import 'package:mobile/features/authentication/domain/entities/user.dart';
import 'package:mobile/features/authentication/domain/failures/auth_failure.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final AuthRemoteDataSource _dataSource;

  @override
  Future<Either<AuthFailure, User>> signIn({
    required String login,
    required String password,
  }) {
    return _authenticate(
      () => _dataSource.signIn(login: login, password: password),
    );
  }

  @override
  Future<Either<AuthFailure, User>> signUp({
    required String login,
    required String password,
  }) {
    return _authenticate(
      () => _dataSource.signUp(login: login, password: password),
    );
  }

  @override
  Future<Either<AuthFailure, Unit>> signOut() async {
    try {
      await _dataSource.signOut();
      return const Right(unit);
    } on AuthDataSourceException catch (error) {
      return Left(AuthFailure(error.message));
    } catch (error) {
      return Left(AuthFailure(error.toString()));
    }
  }

  @override
  Future<Option<User>> currentUser() async {
    try {
      final userDTO = await _dataSource.currentUser();
      if (userDTO == null) {
        return const None();
      }

      return Some(_toUser(userDTO));
    } on AuthDataSourceException {
      return const None();
    }
  }

  Future<Either<AuthFailure, User>> _authenticate(
    Future<AuthUserDTO> Function() callBack,
  ) async {
    try {
      final userDTO = await callBack();
      return Right(_toUser(userDTO));
    } on AuthDataSourceException catch (error) {
      return Left(AuthFailure(error.message));
    } catch (error) {
      return Left(AuthFailure(error.toString()));
    }
  }

  User _toUser(AuthUserDTO dto) {
    return User(id: dto.id, login: dto.login);
  }
}
