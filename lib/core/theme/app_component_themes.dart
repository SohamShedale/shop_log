import 'package:material_ui/material_ui.dart';

import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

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
      cardTheme: const CardThemeData(shape: AppDimensions.shape),
      inputDecorationTheme: const InputDecorationThemeData(
        filled: true,
        contentPadding: AppDimensions.contentPadding,
        border: OutlineInputBorder(borderRadius: AppDimensions.corner),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: AppDimensions.shape,
          minimumSize: const Size(
            AppDimensions.controlHeight,
            AppDimensions.controlHeight,
          ),
          padding: AppDimensions.contentPadding,
          textStyle: type.labelLarge,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        shape: AppDimensions.shape,
      ),
    );
  }
}
