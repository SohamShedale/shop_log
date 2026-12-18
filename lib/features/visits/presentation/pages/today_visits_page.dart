import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_log/app/routing/app_route_names.dart';
import 'package:shop_log/app/routing/app_router.dart';
import 'package:shop_log/core/theme/tokens/app_colors.dart';
import 'package:shop_log/core/theme/tokens/app_radius.dart';
import 'package:shop_log/core/theme/tokens/app_spacing.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';

class TodayVisitsPage extends StatelessWidget {
  const TodayVisitsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text("Today's visits"),
      actions: [
        BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
          builder: (context, state) {
            if (state is! TodayVisitsData || !state.hasUnsynced) {
              return const SizedBox.shrink();
            }
            return TextButton.icon(
              onPressed: state.retrying
                  ? null
                  : () => context.read<TodayVisitsBloc>().add(
                      const TodayVisitsRetryRequested(),
                    ),
              icon: const Icon(Icons.sync),
              label: Text(state.retrying ? 'Retrying…' : 'Retry sync'),
            );
          },
        ),
      ],
    ),
    body: SafeArea(
      child: BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
        builder: (context, state) => switch (state) {
          TodayVisitsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          TodayVisitsEmpty() => const _CenteredMessage(
            title: 'No visits logged today',
            subtitle: 'Tap Log a visit to record your first stop.',
          ),
          TodayVisitsFailure() => _CenteredMessage(
            title: 'Couldn’t load today’s visits.',
            action: FilledButton(
              onPressed: () => context.read<TodayVisitsBloc>().add(
                const TodayVisitsRequested(),
              ),
              child: const Text('Try again'),
            ),
          ),
          TodayVisitsData(:final visits) => _VisitList(visits: visits),
        },
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        await AppRouter.push<void>(context, AppRouteNames.logVisit);
        if (context.mounted) {
          context.read<TodayVisitsBloc>().add(const TodayVisitsRefreshed());
        }
      },
      icon: const Icon(Icons.add),
      label: const Text('Log a visit'),
    ),
  );
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gapLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.gapSmall),
              Text(
                subtitle!,
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.gapMedium),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class _VisitList extends StatelessWidget {
  const _VisitList({required this.visits});

  final List<Visit> visits;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gapMedium,
      AppSpacing.gapMedium,
      AppSpacing.gapMedium,
      AppSpacing.gapLarge * 3,
    ),
    itemCount: visits.length,
    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gapSmall),
    itemBuilder: (context, index) => _VisitCard(visit: visits[index]),
  );
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final note = visit.note;
    final photoPath = visit.photoPath;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gapMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(visit.shopName, style: textTheme.titleMedium),
                ),
                const SizedBox(width: AppSpacing.gapSmall),
                _SyncStatusBadge(status: visit.syncStatus),
              ],
            ),
            const SizedBox(height: AppSpacing.gapSmall / 2),
            Text(visit.outcome, style: textTheme.bodyMedium),
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.gapSmall),
              Text(note, style: textTheme.bodySmall),
            ],
            if (photoPath != null && photoPath.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.gapSmall),
              _VisitPhoto(path: photoPath),
            ],
          ],
        ),
      ),
    );
  }
}

class _VisitPhoto extends StatelessWidget {
  const _VisitPhoto({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    if (!file.existsSync()) return const _MissingPhotoPlaceholder();
    return ClipRRect(
      borderRadius: AppRadius.corner,
      child: Image.file(
        file,
        height: 140,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _MissingPhotoPlaceholder(),
      ),
    );
  }
}

class _MissingPhotoPlaceholder extends StatelessWidget {
  const _MissingPhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: AppRadius.corner,
      ),
      child: SizedBox(
        height: 72,
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.broken_image_outlined,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.gapSmall),
            Text(
              'Photo unavailable',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SyncStatusBadge extends StatelessWidget {
  const _SyncStatusBadge({required this.status});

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
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color),
        borderRadius: AppRadius.corner,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gapSmall,
          vertical: AppSpacing.gapSmall / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: AppSpacing.gapSmall / 2),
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
