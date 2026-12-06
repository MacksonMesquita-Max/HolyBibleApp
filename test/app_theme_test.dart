import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/app/theme/app_theme.dart';

void main() {
  test('estilo das barras do sistema acompanha o tema escuro', () {
    final theme = _themeFor(Brightness.dark);
    final style = AppTheme.systemUiOverlayStyle(theme);

    expect(style.systemNavigationBarColor, theme.colorScheme.surfaceContainer);
    expect(
      style.systemNavigationBarDividerColor,
      style.systemNavigationBarColor,
    );
    expect(style.systemNavigationBarIconBrightness, Brightness.light);
    expect(style.statusBarIconBrightness, Brightness.light);
    expect(style.systemNavigationBarContrastEnforced, isFalse);
  });

  test('estilo das barras do sistema acompanha o tema claro', () {
    final theme = _themeFor(Brightness.light);
    final style = AppTheme.systemUiOverlayStyle(theme);

    expect(style.systemNavigationBarColor, theme.colorScheme.surfaceContainer);
    expect(
      style.systemNavigationBarDividerColor,
      style.systemNavigationBarColor,
    );
    expect(style.systemNavigationBarIconBrightness, Brightness.dark);
    expect(style.statusBarIconBrightness, Brightness.dark);
    expect(style.systemNavigationBarContrastEnforced, isFalse);
  });
}

ThemeData _themeFor(Brightness brightness) {
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.brown,
      brightness: brightness,
    ),
  );
}
