import 'package:mobile/features/authentication/data/dtos/auth_user_dto.dart';

abstract class AuthRemoteDataSource {
  Future<AuthUserDTO> signIn({required String login, required String password});

  Future<AuthUserDTO> signUp({required String login, required String password});

  Future<void> signOut();

  Future<AuthUserDTO?> currentUser();
}
