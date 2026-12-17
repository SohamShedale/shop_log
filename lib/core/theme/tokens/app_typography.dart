import 'package:material_ui/material_ui.dart';

import 'app_font_sizes.dart';

abstract final class AppTypography {
  static TextTheme build(TextTheme base) => base.copyWith(
    titleLarge: base.titleLarge?.copyWith(fontSize: AppFontSizes.titleLarge, fontWeight: FontWeight.w600),
    labelLarge: base.labelLarge?.copyWith(fontSize: AppFontSizes.labelLarge, fontWeight: FontWeight.w600),
  );
}
