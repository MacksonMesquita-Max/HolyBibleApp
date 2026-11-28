import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({required this.readingFont});

  static final TextTheme base = GoogleFonts.poppinsTextTheme();
  static const AppTextStyles defaults = AppTextStyles(
    readingFont: TextStyle(fontFamily: 'serif'),
  );

  static AppTextStyles fromTheme(ThemeData theme) {
    return theme.extension<AppTextStyles>() ?? defaults;
  }

  final TextStyle readingFont;

  TextStyle readingStyle(TextStyle? baseStyle) {
    return (baseStyle ?? const TextStyle()).merge(readingFont);
  }

  @override
  AppTextStyles copyWith({TextStyle? readingFont}) {
    return AppTextStyles(readingFont: readingFont ?? this.readingFont);
  }

  @override
  AppTextStyles lerp(covariant AppTextStyles? other, double t) {
    if (other == null) return this;

    return AppTextStyles(
      readingFont: TextStyle.lerp(readingFont, other.readingFont, t)!,
    );
  }
}
