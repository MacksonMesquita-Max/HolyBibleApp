import '../../../../core/domain/entities/app_user.dart';
import '../../../../core/utils/validators/full_name_validator.dart';
import '../../application/ports/authentication_repository.dart';
import '../datasources/local_session_data_source.dart';
import 'mock_authentication_repository.dart';

class LocalAuthenticationRepository implements AuthenticationRepository {
  const LocalAuthenticationRepository(
    this._mockAuthenticationRepository,
    this._localSessionDataSource,
  );

  final MockAuthenticationRepository _mockAuthenticationRepository;
  final LocalSessionDataSource _localSessionDataSource;

  @override
  Future<void> signIn({
    required String fullName,
    required String password,
  }) async {
    await _mockAuthenticationRepository.signIn(
      fullName: fullName,
      password: password,
    );
    await _localSessionDataSource.saveFullName(fullName.trim());
  }

  @override
  Future<AppUser?> restoreSession() async {
    final fullName = (await _localSessionDataSource.readFullName())?.trim();
    if (fullName == null || FullNameValidator.validate(fullName) != null) {
      if (fullName != null) {
        await _localSessionDataSource.clearSession();
      }
      return null;
    }

    return AppUser(
      fullName: fullName,
      profilePhotoPath: await _localSessionDataSource.readProfilePhotoPath(),
    );
  }

  @override
  Future<String> saveProfilePhoto(String sourcePath) {
    return _localSessionDataSource.saveProfilePhoto(sourcePath);
  }

  @override
  Future<void> signOut() {
    return _localSessionDataSource.clearSession();
  }
}
