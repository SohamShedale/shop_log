import 'package:material_ui/material_ui.dart';

import 'package:shop_log/core/theme/app_component_themes.dart';
import 'package:shop_log/core/theme/tokens/app_colors.dart';
import 'package:shop_log/core/theme/tokens/app_typography.dart';

abstract final class ShopLogTheme {
  static final light = _build(AppColors.light);
  static final dark = _build(AppColors.dark);

  static ThemeData _build(ColorScheme colors) {
    final base = ThemeData(useMaterial3: true, colorScheme: colors);
    return AppComponentThemes.apply(base.copyWith(textTheme: AppTypography.build(base.textTheme)));
  }
}
