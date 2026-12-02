abstract interface class LocalSessionDataSource {
  Future<void> saveFullName(String fullName);

  Future<String?> readFullName();

  Future<void> clearSession();
}
