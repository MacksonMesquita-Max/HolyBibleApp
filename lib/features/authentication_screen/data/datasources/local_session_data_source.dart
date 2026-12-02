abstract interface class LocalSessionDataSource {
  Future<void> saveFullName(String fullName);

  Future<String?> readFullName();

  Future<String> saveProfilePhoto(String sourcePath);

  Future<String?> readProfilePhotoPath();

  Future<void> clearSession();
}
