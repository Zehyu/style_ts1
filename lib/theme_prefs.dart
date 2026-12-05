
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemePrefs {
  // Secure storage backed by Android Keystore.
  static final _storage = FlutterSecureStorage();

  static const String _themeKey = 'app_theme_mode';

  /// Load the saved theme preference.
  /// Default to Dark Mode when no preference is saved.
  static Future<bool> loadThemeMode() async {
    final value = await _storage.read(
      key: _themeKey,
    );

    return value != 'light';
  }

  /// Save the selected theme as an encrypted key-value pair.
  static Future<void> saveThemeMode(bool isDarkMode) async {
    await _storage.write(
      key: _themeKey,
      value: isDarkMode ? 'dark' : 'light',
    );
  }
}
