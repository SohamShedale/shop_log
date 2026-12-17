import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const brand = Color(0xFF005C53);

  // Material supplies the companion container, foreground and surface roles.
  static final light = ColorScheme.fromSeed(seedColor: brand).copyWith(
    primary: brand,
    onPrimary: Colors.white,
    secondary: const Color(0xFF465E5B),
    onSecondary: Colors.white,
    tertiary: const Color(0xFF785900),
    onTertiary: Colors.white,
    outline: const Color(0xFF657572),
  );
  static final dark = ColorScheme.fromSeed(seedColor: brand, brightness: Brightness.dark).copyWith(
    primary: const Color(0xFF80D5C8),
    onPrimary: const Color(0xFF003730),
    secondary: const Color(0xFFB3CCC6),
    onSecondary: const Color(0xFF1F3531),
    tertiary: const Color(0xFFFFD889),
    onTertiary: const Color(0xFF402D00),
    outline: const Color(0xFF91A39E),
  );
}

extension ShopLogColorRoles on ColorScheme {
  Color get border => outline;
  Color get synced => primary;
  Color get pending => tertiary;
  Color get syncFailed => error;
}
