import 'package:material_ui/material_ui.dart';

/// Single source of truth for spacing, radii, icon sizes, and layout dimensions.
abstract final class AppDimensions {
  // Spacing
  static const gap2 = 2.0;
  static const gap4 = 4.0;
  static const gap6 = 6.0;
  static const gapSmall = 8.0;
  static const gap12 = 12.0;
  static const gapMedium = 16.0;
  static const gapLarge = 24.0;
  static const listBottomClearance = gapLarge * 3.5;

  // Padding & Insets
  static const contentPadding = EdgeInsets.symmetric(
    horizontal: gapMedium,
    vertical: gapSmall,
  );
  static const badgePadding = EdgeInsets.symmetric(
    horizontal: gapSmall + gap2,
    vertical: gap4,
  );
  static const emptyPhotoCardPadding = EdgeInsets.symmetric(
    horizontal: gapMedium,
    vertical: gapLarge,
  );
  static const listPadding = EdgeInsets.fromLTRB(
    gapMedium,
    gapSmall,
    gapMedium,
    listBottomClearance,
  );
  static const detailSheetPadding = EdgeInsets.fromLTRB(
    gapLarge,
    0,
    gapLarge,
    gapLarge,
  );
  static const appBarActionPadding = EdgeInsets.only(right: gapSmall);

  // Radii & Shapes
  static const radiusMedium = 12.0;
  static const radiusPill = 99.0;
  static const corner = BorderRadius.all(Radius.circular(radiusMedium));
  static const pillCorner = BorderRadius.all(Radius.circular(radiusPill));
  static const shape = RoundedRectangleBorder(borderRadius: corner);
  static const pillShape = StadiumBorder();

  // Control & Media Sizes
  static const controlHeight = kMinInteractiveDimension;
  static const compactFabHeight = 44.0;
  static const compactFabElevation = 2.0;
  static const spinnerSmall = 14.0;
  static const strokeThin = 2.0;
  static const statusRailWidth = 4.0;
  static const thumbnailWidth = 68.0;
  static const thumbnailHeight = 68.0;
  static const missingChipWidth = 84.0;
  static const previewPhotoHeight = 170.0;
  static const detailPhotoHeight = 200.0;
  static const iconBadgeSmall = 44.0;
  static const iconBadgeLarge = 72.0;

  // Icon Sizes
  static const iconSmall = 14.0;
  static const iconMedium = 16.0;
  static const iconStandard = 18.0;
  static const iconAlert = 20.0;
  static const iconLarge = 32.0;

  // Typography & Line Limits
  static const missingLabelFontSize = 10.0;
  static const notePreviewMaxLines = 2;
  static const missingLabelMaxLines = 2;
  static const noteMinLines = 1;
  static const noteMaxLines = 4;

  // Opacity
  static const badgeBackgroundAlpha = 0.12;
}
