import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

class CircularIconBadge extends StatelessWidget {
  const CircularIconBadge({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    this.size = AppDimensions.iconBadgeLarge,
    this.iconSize = AppDimensions.iconLarge,
    super.key,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
    child: Icon(icon, size: iconSize, color: iconColor),
  );
}
