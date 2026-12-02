import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:verbum/features/authentication_screen/data/datasources/local_session_data_source.dart';
import 'package:verbum/features/authentication_screen/data/datasources/shared_preferences_local_session_data_source.dart';
import 'package:verbum/features/authentication_screen/data/repositories/local_authentication_repository.dart';
import 'package:verbum/features/authentication_screen/data/repositories/mock_authentication_repository.dart';

void main() {
  group('LocalAuthenticationRepository', () {
    test('persiste o nome somente após o login mockado', () async {
      final sessionDataSource = _FakeLocalSessionDataSource();
      final repository = _createRepository(sessionDataSource);

      await repository.signIn(
        fullName: 'Ana Silva',
        password: 'senha-temporaria',
      );

      expect(sessionDataSource.fullName, 'Ana Silva');
    });

    test('restaura uma sessão válida', () async {
      final sessionDataSource = _FakeLocalSessionDataSource()
        ..fullName = 'Ana Silva'
        ..profilePhotoPath = 'profile.jpg';
      final repository = _createRepository(sessionDataSource);

      final user = await repository.restoreSession();

      expect(user?.fullName, 'Ana Silva');
      expect(user?.profilePhotoPath, 'profile.jpg');
    });

    test('salva a foto de perfil na sessão', () async {
      final sessionDataSource = _FakeLocalSessionDataSource();
      final repository = _createRepository(sessionDataSource);

      final savedPath = await repository.saveProfilePhoto('gallery/photo.jpg');

      expect(savedPath, 'gallery/photo.jpg');
      expect(sessionDataSource.profilePhotoPath, savedPath);
    });

    test('remove uma sessão inválida e retorna ausência', () async {
      final sessionDataSource = _FakeLocalSessionDataSource()..fullName = 'Ana';
      final repository = _createRepository(sessionDataSource);

      expect(await repository.restoreSession(), isNull);
      expect(sessionDataSource.fullName, isNull);
    });

    test('encerra somente a sessão', () async {
      final sessionDataSource = _FakeLocalSessionDataSource()
        ..fullName = 'Ana Silva';
      final repository = _createRepository(sessionDataSource);

      await repository.signOut();

      expect(sessionDataSource.fullName, isNull);
      expect(sessionDataSource.profilePhotoPath, isNull);
    });
  });

  test(
    'SharedPreferences datasource remove apenas a chave de sessão',
    () async {
      final store = InMemorySharedPreferencesAsync.empty();
      SharedPreferencesAsyncPlatform.instance = store;
      final preferences = SharedPreferencesAsync();
      const unrelatedKey = 'app_theme_mode';
      await preferences.setString(unrelatedKey, '[]');
      final dataSource = SharedPreferencesLocalSessionDataSource(
        preferences: preferences,
      );

      await dataSource.saveFullName('Ana Silva');
      expect(await dataSource.readFullName(), 'Ana Silva');
      await dataSource.clearSession();

      expect(await dataSource.readFullName(), isNull);
      expect(await preferences.getString(unrelatedKey), '[]');
    },
  );

  test(
    'persiste a foto em arquivo e remove o arquivo ao limpar sessão',
    () async {
      final store = InMemorySharedPreferencesAsync.empty();
      SharedPreferencesAsyncPlatform.instance = store;
      final preferences = SharedPreferencesAsync();
      final supportDirectory = await Directory.systemTemp.createTemp(
        'verbum-profile-test-',
      );
      final sourceFile = File(
        '${supportDirectory.path}${Platform.pathSeparator}source.jpg',
      );
      await sourceFile.writeAsBytes([1, 2, 3]);
      final dataSource = SharedPreferencesLocalSessionDataSource(
        preferences: preferences,
        supportDirectoryProvider: () async => supportDirectory,
      );

      try {
        final savedPath = await dataSource.saveProfilePhoto(sourceFile.path);
        await dataSource.saveFullName('Ana Silva');

        expect(await File(savedPath).exists(), isTrue);
        expect(await dataSource.readProfilePhotoPath(), savedPath);

        await dataSource.clearSession();

        expect(await File(savedPath).exists(), isFalse);
        expect(await dataSource.readFullName(), isNull);
        expect(await dataSource.readProfilePhotoPath(), isNull);
      } finally {
        await supportDirectory.delete(recursive: true);
      }
    },
  );
}

LocalAuthenticationRepository _createRepository(
  LocalSessionDataSource sessionDataSource,
) {
  return LocalAuthenticationRepository(
    MockAuthenticationRepository(),
    sessionDataSource,
  );
}

class _FakeLocalSessionDataSource implements LocalSessionDataSource {
  String? fullName;
  String? profilePhotoPath;

  @override
  Future<void> saveFullName(String fullName) async {
    this.fullName = fullName;
  }

  @override
  Future<String?> readFullName() async => fullName;

  @override
  Future<String> saveProfilePhoto(String sourcePath) async {
    profilePhotoPath = sourcePath;
    return sourcePath;
  }

  @override
  Future<String?> readProfilePhotoPath() async => profilePhotoPath;

  @override
  Future<void> clearSession() async {
    fullName = null;
    profilePhotoPath = null;
  }
}
