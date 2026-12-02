import 'package:shared_preferences/shared_preferences.dart';

import 'local_session_data_source.dart';

class SharedPreferencesLocalSessionDataSource
    implements LocalSessionDataSource {
  SharedPreferencesLocalSessionDataSource({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _fullNameKey = 'verbum.auth.session.full_name';

  final SharedPreferencesAsync _preferences;

  @override
  Future<void> saveFullName(String fullName) {
    return _preferences.setString(_fullNameKey, fullName);
  }

  @override
  Future<String?> readFullName() {
    return _preferences.getString(_fullNameKey);
  }

  @override
  Future<void> clearSession() {
    return _preferences.remove(_fullNameKey);
  }
}
