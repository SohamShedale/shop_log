import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/core/widgets/circular_icon_badge.dart';

class CenteredMessage extends StatelessWidget {
  const CenteredMessage({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.action,
    super.key,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.gapLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularIconBadge(
              icon: icon,
              backgroundColor: iconBackground,
              iconColor: iconColor,
            ),
            const SizedBox(height: AppDimensions.gapMedium),
            Text(
              title,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppDimensions.gapSmall),
              Text(
                subtitle!,
                style: textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppDimensions.gapLarge),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
