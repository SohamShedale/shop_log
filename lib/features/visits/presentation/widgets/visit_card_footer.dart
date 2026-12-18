import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/presentation/widgets/sync_status_badge.dart';

class VisitCardFooter extends StatelessWidget {
  const VisitCardFooter({required this.visit, super.key});

  final Visit visit;

  static String _formatTime(DateTime createdAt) {
    final local = createdAt.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppDimensions.gap4,
          children: [
            Icon(
              Icons.schedule,
              size: AppDimensions.iconSmall,
              color: colors.onSurfaceVariant,
            ),
            Text(
              _formatTime(visit.createdAt),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        SyncStatusBadge(status: visit.syncStatus),
      ],
    );
  }
}
