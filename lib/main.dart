
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'aesthetic_screen.dart';
import 'auth_screen.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'theme_prefs.dart';
import 'wardrobe_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  db = await AppDatabase.open();

  // Load saved theme preference from Android Keystore.
  final isDarkMode = await ThemePrefs.loadThemeMode();

  runApp(
    StyleApp(
      initialDarkMode: isDarkMode,
    ),
  );
}

class StyleApp extends StatefulWidget {
  const StyleApp({
    super.key,
    this.initialDarkMode = true,
  });

  final bool initialDarkMode;

  @override
  State<StyleApp> createState() => _StyleAppState();
}

class _StyleAppState extends State<StyleApp> {
  User? _user;

  bool _changingStyle = false;

  late bool _isDarkMode;

  bool _savingTheme = false;

  @override
  void initState() {
    super.initState();

    _isDarkMode = widget.initialDarkMode;
  }

  // Switch Light/Dark Mode and save the preference.
  Future<void> _toggleTheme() async {
    if (_savingTheme) return;

    final previousMode = _isDarkMode;

    setState(() {
      _isDarkMode = !_isDarkMode;
      _savingTheme = true;
    });

    try {
      await ThemePrefs.saveThemeMode(_isDarkMode);
    } catch (e) {
      debugPrint('Could not save theme: $e');

      if (mounted) {
        setState(() {
          _isDarkMode = previousMode;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _savingTheme = false;
        });
      }
    }
  }

  void _onLogin(User u) => setState(() {
    _user = u;
    _changingStyle = false;
  });

  void _onAestheticSaved(String id) => setState(() {
    _user = User(
      _user!.id,
      _user!.email,
      id,
    );

    _changingStyle = false;
  });

  void _logout() => setState(() {
    _user = null;
  });

  @override
  Widget build(BuildContext context) {
    final a = aestheticById(_user?.aesthetic);

    final accent =
    a == null ? AppColors.brand : Color(a.color);

    Widget screen;

    // Login screen.
    if (_user == null) {
      screen = AuthScreen(
        onLogin: _onLogin,
      );
    }

    // Aesthetic selection screen.
    else if (_user!.aesthetic == null ||
        _changingStyle) {
      screen = AestheticPickerScreen(
        user: _user!,
        onSaved: _onAestheticSaved,

        onCancel: _user!.aesthetic == null
            ? null
            : () => setState(
              () => _changingStyle = false,
        ),

        onLogout: _logout,
      );
    }

    // Wardrobe screen.
    else {
      screen = WardrobeScreen(
        key: ValueKey(
          '${_user!.id}-${_user!.aesthetic}',
        ),

        user: _user!,

        onChangeStyle: () => setState(
              () => _changingStyle = true,
        ),

        onLogout: _logout,

        // Pass theme state and toggle function.
        isDarkMode: _isDarkMode,

        onToggleTheme: _toggleTheme,
      );
    }

    return MaterialApp(
      title: 'StyleTS',

      debugShowCheckedModeBanner: false,

      // Light Mode theme.
      theme: appTheme(
        accent,
        isDarkMode: false,
      ),

      // Dark Mode theme.
      darkTheme: appTheme(
        accent,
        isDarkMode: true,
      ),

      // Apply the saved theme preference.
      themeMode: _isDarkMode
          ? ThemeMode.dark
          : ThemeMode.light,

      // Change Android status-bar and navigation-bar colours.
      builder: (context, child) =>
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: (_isDarkMode
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
                .copyWith(
              statusBarColor: Colors.transparent,

              systemNavigationBarColor: _isDarkMode
                  ? AppColors.bg
                  : AppColors.lightBg,

              systemNavigationBarIconBrightness:
              _isDarkMode
                  ? Brightness.light
                  : Brightness.dark,
            ),

            child: child!,
          ),

      // Animated transitions between screens.
      home: AnimatedSwitcher(
        duration: const Duration(
          milliseconds: 350,
        ),

        switchInCurve: Curves.easeOutCubic,

        switchOutCurve: Curves.easeInCubic,

        transitionBuilder: (child, animation) =>
            FadeTransition(
              opacity: animation,

              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.03),
                  end: Offset.zero,
                ).animate(animation),

                child: child,
              ),
            ),

        child: screen,
      ),
    );
  }
}
