import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/theme/tokens/app_colors.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({required this.status, super.key});

  final VisitSyncStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (label, icon, color) = switch (status) {
      VisitSyncStatus.pending => ('Pending', Icons.schedule, colors.pending),
      VisitSyncStatus.synced => (
        'Synced',
        Icons.check_circle_outline,
        colors.synced,
      ),
      VisitSyncStatus.failed => (
        'Sync failed',
        Icons.error_outline,
        colors.syncFailed,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: AppDimensions.badgeBackgroundAlpha),
        border: Border.all(color: color),
        borderRadius: AppDimensions.pillCorner,
      ),
      child: Padding(
        padding: AppDimensions.badgePadding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppDimensions.gap4,
          children: [
            Icon(icon, size: AppDimensions.iconSmall, color: color),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
