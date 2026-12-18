import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/core/widgets/circular_icon_badge.dart';

class EmptyPhotoPrompt extends StatelessWidget {
  const EmptyPhotoPrompt({required this.busy, required this.onTap, super.key});

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: AppDimensions.corner,
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: Padding(
          padding: AppDimensions.emptyPhotoCardPadding,
          child: Column(
            children: [
              CircularIconBadge(
                icon: Icons.add_a_photo_outlined,
                backgroundColor: colors.primaryContainer,
                iconColor: colors.onPrimaryContainer,
                size: AppDimensions.iconBadgeSmall,
                iconSize: AppDimensions.iconAlert,
              ),
              const SizedBox(height: AppDimensions.gapSmall),
              Text('Attach shop photo', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppDimensions.gap2),
              Text(
                'Camera or gallery',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
