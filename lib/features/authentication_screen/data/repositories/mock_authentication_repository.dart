class MockAuthenticationRepository {
  Future<void> signIn({
    required String fullName,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}
