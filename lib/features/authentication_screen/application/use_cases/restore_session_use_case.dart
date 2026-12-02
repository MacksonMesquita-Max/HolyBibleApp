import '../../../../core/domain/entities/app_user.dart';
import '../ports/authentication_repository.dart';

class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._authenticationRepository);

  final AuthenticationRepository _authenticationRepository;

  Future<AppUser?> execute() {
    return _authenticationRepository.restoreSession();
  }
}
