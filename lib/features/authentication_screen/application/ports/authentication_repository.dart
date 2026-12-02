import '../../../../core/domain/entities/app_user.dart';

abstract interface class AuthenticationRepository {
  Future<void> signIn({required String fullName, required String password});

  Future<AppUser?> restoreSession();

  Future<String> saveProfilePhoto(String sourcePath);

  Future<void> signOut();
}
