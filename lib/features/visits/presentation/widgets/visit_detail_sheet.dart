import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';
import 'package:shop_log/features/visits/presentation/widgets/missing_photo_chip.dart';
import 'package:shop_log/features/visits/presentation/widgets/sync_status_badge.dart';
import 'package:shop_log/features/visits/presentation/widgets/visit_photo_view.dart';

class VisitDetailSheet extends StatelessWidget {
  const VisitDetailSheet({required this.visit, super.key});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final note = visit.note;
    final photoPath = visit.photoPath;
    final local = visit.createdAt.toLocal();
    final time =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';

    return SafeArea(
      child: Padding(
        padding: AppDimensions.detailSheetPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppDimensions.gapMedium,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppDimensions.gapSmall,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        visit.shopName,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    SyncStatusBadge(status: visit.syncStatus),
                  ],
                ),
                Text(
                  'Logged at $time · ${visit.outcome}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (note != null && note.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(AppDimensions.gapMedium),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: AppDimensions.corner,
                ),
                child: Text(note, style: theme.textTheme.bodyMedium),
              ),
            if (photoPath != null && photoPath.isNotEmpty)
              VisitPhotoView(
                path: photoPath,
                height: AppDimensions.detailPhotoHeight,
                fallback: const MissingPhotoChip(),
              ),
            if (visit.syncStatus != VisitSyncStatus.synced)
              FilledButton.icon(
                style: FilledButton.styleFrom(shape: AppDimensions.pillShape),
                onPressed: () {
                  context.read<TodayVisitsBloc>().add(
                    const TodayVisitsRetryRequested(),
                  );
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.sync),
                label: const Text('Retry sync now'),
              ),
          ],
        ),
      ),
    );
  }
}
