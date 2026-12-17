import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const gapSmall = 8.0;
  static const gapMedium = 16.0;
  static const gapLarge = 24.0;
  static const controlHeight = kMinInteractiveDimension;
  static const contentPadding = EdgeInsets.symmetric(horizontal: gapMedium, vertical: gapSmall);
}
