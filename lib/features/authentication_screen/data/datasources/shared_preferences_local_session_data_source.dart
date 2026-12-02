import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

import 'local_session_data_source.dart';

class SharedPreferencesLocalSessionDataSource
    implements LocalSessionDataSource {
  SharedPreferencesLocalSessionDataSource({
    SharedPreferencesAsync? preferences,
    Future<Directory> Function()? supportDirectoryProvider,
  }) : _preferences = preferences ?? SharedPreferencesAsync(),
       _supportDirectoryProvider =
           supportDirectoryProvider ?? getApplicationSupportDirectory;

  static const String _fullNameKey = 'verbum.auth.session.full_name';
  static const String _profilePhotoPathKey =
      'verbum.auth.session.profile_photo_path';

  final SharedPreferencesAsync _preferences;
  final Future<Directory> Function() _supportDirectoryProvider;

  @override
  Future<void> saveFullName(String fullName) {
    return _preferences.setString(_fullNameKey, fullName);
  }

  @override
  Future<String?> readFullName() {
    return _preferences.getString(_fullNameKey);
  }

  @override
  Future<String> saveProfilePhoto(String sourcePath) async {
    final source = File(sourcePath);
    final bytes = await source.readAsBytes();
    final directory = await _profilePhotoDirectory();
    final photoFile = File(
      '${directory.path}${Platform.pathSeparator}'
      'profile_${DateTime.now().microsecondsSinceEpoch}.img',
    );
    await photoFile.writeAsBytes(bytes, flush: true);

    final previousPath = await _preferences.getString(_profilePhotoPathKey);
    try {
      await _preferences.setString(_profilePhotoPathKey, photoFile.path);
    } catch (_) {
      await photoFile.delete();
      rethrow;
    }

    if (previousPath != null && previousPath != photoFile.path) {
      try {
        await _deleteManagedPhoto(previousPath);
      } catch (_) {
        // Keep the new profile photo even if an obsolete file cannot be removed.
      }
    }

    return photoFile.path;
  }

  @override
  Future<String?> readProfilePhotoPath() async {
    final photoPath = await _preferences.getString(_profilePhotoPathKey);
    if (photoPath == null) return null;
    if (await File(photoPath).exists()) return photoPath;

    await _preferences.remove(_profilePhotoPathKey);
    return null;
  }

  @override
  Future<void> clearSession() async {
    final photoPath = await _preferences.getString(_profilePhotoPathKey);
    if (photoPath != null) {
      await _deleteManagedPhoto(photoPath);
    }
    await Future.wait([
      _preferences.remove(_fullNameKey),
      _preferences.remove(_profilePhotoPathKey),
    ]);
  }

  Future<Directory> _profilePhotoDirectory() async {
    final supportDirectory = await _supportDirectoryProvider();
    final directory = Directory(
      '${supportDirectory.path}${Platform.pathSeparator}'
      'verbum_profile_photos',
    );
    await directory.create(recursive: true);
    return directory;
  }

  Future<void> _deleteManagedPhoto(String photoPath) async {
    final directory = await _profilePhotoDirectory();
    final managedPrefix = '${directory.absolute.path}${Platform.pathSeparator}';
    final absolutePhotoPath = File(photoPath).absolute.path;
    if (!absolutePhotoPath.startsWith(managedPrefix)) return;

    final photoFile = File(absolutePhotoPath);
    if (await photoFile.exists()) {
      await photoFile.delete();
    }
  }
}
