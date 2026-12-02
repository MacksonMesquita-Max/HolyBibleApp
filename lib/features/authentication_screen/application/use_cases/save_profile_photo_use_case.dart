import '../ports/authentication_repository.dart';

class SaveProfilePhotoUseCase {
  const SaveProfilePhotoUseCase(this._authenticationRepository);

  final AuthenticationRepository _authenticationRepository;

  Future<String> execute(String sourcePath) {
    return _authenticationRepository.saveProfilePhoto(sourcePath);
  }
}
