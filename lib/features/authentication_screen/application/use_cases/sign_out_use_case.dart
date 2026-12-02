import '../ports/authentication_repository.dart';

class SignOutUseCase {
  const SignOutUseCase(this._authenticationRepository);

  final AuthenticationRepository _authenticationRepository;

  Future<void> execute() {
    return _authenticationRepository.signOut();
  }
}
