import 'package:shared_preferences/shared_preferences.dart';

import '../../core/domain/entities/app_user.dart';
import 'application/ports/authentication_repository.dart';
import 'application/use_cases/restore_session_use_case.dart';
import 'application/use_cases/save_profile_photo_use_case.dart';
import 'application/use_cases/sign_out_use_case.dart';
import 'application/use_cases/sign_in_with_email_use_case.dart';
import 'data/repositories/mock_authentication_repository.dart';
import 'data/datasources/shared_preferences_local_session_data_source.dart';
import 'data/repositories/local_authentication_repository.dart';
import 'presentation/pages/login_page.dart';

class AuthenticationModule {
  AuthenticationModule._({
    required this.signInUseCase,
    required this.restoreSessionUseCase,
    required this.saveProfilePhotoUseCase,
    required this.signOutUseCase,
  });

  factory AuthenticationModule.create({
    AuthenticationRepository? authenticationRepository,
  }) {
    final repository =
        authenticationRepository ??
        LocalAuthenticationRepository(
          MockAuthenticationRepository(),
          SharedPreferencesLocalSessionDataSource(
            preferences: SharedPreferencesAsync(),
          ),
        );

    return AuthenticationModule._(
      signInUseCase: SignInUseCase(repository),
      restoreSessionUseCase: RestoreSessionUseCase(repository),
      saveProfilePhotoUseCase: SaveProfilePhotoUseCase(repository),
      signOutUseCase: SignOutUseCase(repository),
    );
  }

  final SignInUseCase signInUseCase;
  final RestoreSessionUseCase restoreSessionUseCase;
  final SaveProfilePhotoUseCase saveProfilePhotoUseCase;
  final SignOutUseCase signOutUseCase;

  Future<AppUser?> restoreSession() {
    return restoreSessionUseCase.execute();
  }

  Future<String> saveProfilePhoto(String sourcePath) {
    return saveProfilePhotoUseCase.execute(sourcePath);
  }

  Future<void> signOut() {
    return signOutUseCase.execute();
  }

  LoginPage buildLoginPage({required void Function(String) onAuthenticated}) {
    return LoginPage(
      signInUseCase: signInUseCase,
      onAuthenticated: onAuthenticated,
    );
  }
}
