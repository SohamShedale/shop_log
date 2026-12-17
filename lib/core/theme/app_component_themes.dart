import 'package:material_ui/material_ui.dart';

import 'package:shop_log/core/theme/tokens/app_radius.dart';
import 'package:shop_log/core/theme/tokens/app_spacing.dart';

abstract final class AppComponentThemes {
  static ThemeData apply(ThemeData base) {
    final colors = base.colorScheme;
    final type = base.textTheme;
    return base.copyWith(
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        titleTextStyle: type.titleLarge?.copyWith(color: colors.onSurface),
      ),
      cardTheme: const CardThemeData(shape: AppRadius.shape),
      inputDecorationTheme: const InputDecorationThemeData(
        filled: true,
        contentPadding: AppSpacing.contentPadding,
        border: OutlineInputBorder(borderRadius: AppRadius.corner),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: AppRadius.shape,
          minimumSize: const Size(AppSpacing.controlHeight, AppSpacing.controlHeight),
          padding: AppSpacing.contentPadding,
          textStyle: type.labelLarge,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(shape: AppRadius.shape),
    );
  }
}
