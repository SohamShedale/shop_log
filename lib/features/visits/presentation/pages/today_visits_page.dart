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

enum _VisitFilter { all, needsSync, synced }

class TodayVisitsPage extends StatefulWidget {
  const TodayVisitsPage({super.key});

  @override
  State<TodayVisitsPage> createState() => _TodayVisitsPageState();
}

class _TodayVisitsPageState extends State<TodayVisitsPage> {
  _VisitFilter _filter = _VisitFilter.all;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text("Today's visits"),
      centerTitle: false,
      actions: [
        BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
          builder: (context, state) {
            if (state is! TodayVisitsData) return const SizedBox.shrink();
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.hasUnsynced)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.gapSmall),
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        shape: const StadiumBorder(),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: state.retrying
                          ? null
                          : () => context.read<TodayVisitsBloc>().add(
                              const TodayVisitsRetryRequested(),
                            ),
                      icon: state.retrying
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sync, size: 16),
                      label: Text(state.retrying ? 'Retrying…' : 'Retry sync'),
                    ),
                  ),
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: () => context.read<TodayVisitsBloc>().add(
                    const TodayVisitsRefreshed(),
                  ),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            );
          },
        ),
      ],
    ),
    body: SafeArea(
      child: BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
        builder: (context, state) {
          final colors = Theme.of(context).colorScheme;
          return switch (state) {
            TodayVisitsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            TodayVisitsEmpty() => _CenteredMessage(
              icon: Icons.storefront_outlined,
              iconBackground: colors.primaryContainer,
              iconColor: colors.onPrimaryContainer,
              title: 'No visits logged today',
              subtitle: 'Tap Log a visit to record your first stop.',
            ),
            TodayVisitsFailure() => _CenteredMessage(
              icon: Icons.cloud_off_outlined,
              iconBackground: colors.errorContainer,
              iconColor: colors.onErrorContainer,
              title: 'Couldn’t load today’s visits.',
              action: FilledButton.icon(
                style: FilledButton.styleFrom(shape: const StadiumBorder()),
                onPressed: () => context.read<TodayVisitsBloc>().add(
                  const TodayVisitsRequested(),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ),
            TodayVisitsData(:final visits) => _VisitsBody(
              visits: visits,
              filter: _filter,
              onFilterChanged: (next) => setState(() => _filter = next),
            ),
          };
        },
      ),
    ),
    floatingActionButton: SizedBox(
      height: 44,
      child: FloatingActionButton.extended(
        shape: const StadiumBorder(),
        extendedPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gapMedium,
        ),
        elevation: 2,
        onPressed: () async {
          await AppRouter.push<void>(context, AppRouteNames.logVisit);
          if (context.mounted) {
            context.read<TodayVisitsBloc>().add(const TodayVisitsRefreshed());
          }
        },
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Log a visit'),
      ),
    ),
  );
}

class _VisitsBody extends StatelessWidget {
  const _VisitsBody({
    required this.visits,
    required this.filter,
    required this.onFilterChanged,
  });

  final List<Visit> visits;
  final _VisitFilter filter;
  final ValueChanged<_VisitFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final syncedCount = visits
        .where((v) => v.syncStatus == VisitSyncStatus.synced)
        .length;
    final unsyncedCount = visits.length - syncedCount;
    final filtered = switch (filter) {
      _VisitFilter.all => visits,
      _VisitFilter.needsSync =>
        visits.where((v) => v.syncStatus != VisitSyncStatus.synced).toList(),
      _VisitFilter.synced =>
        visits.where((v) => v.syncStatus == VisitSyncStatus.synced).toList(),
    };

    return RefreshIndicator(
      onRefresh: () async {
        context.read<TodayVisitsBloc>().add(const TodayVisitsRefreshed());
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gapMedium,
          AppSpacing.gapSmall,
          AppSpacing.gapMedium,
          AppSpacing.gapLarge * 3.5,
        ),
        children: [
          _FilterBar(
            selected: filter,
            total: visits.length,
            unsynced: unsyncedCount,
            synced: syncedCount,
            onSelected: onFilterChanged,
          ),
          const SizedBox(height: AppSpacing.gapMedium),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.gapLarge),
              child: Center(
                child: Text(
                  filter == _VisitFilter.needsSync
                      ? 'All visits are synced.'
                      : 'No synced visits yet.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < filtered.length; i++) ...[
              _VisitCard(
                visit: filtered[i],
                onTap: () => _showVisitDetails(context, filtered[i]),
              ),
              if (i < filtered.length - 1)
                const SizedBox(height: AppSpacing.gapSmall + 4),
            ],
        ],
      ),
    );
  }

  void _showVisitDetails(BuildContext context, Visit visit) {
    final bloc = context.read<TodayVisitsBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _VisitDetailSheet(visit: visit),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.total,
    required this.unsynced,
    required this.synced,
    required this.onSelected,
  });

  final _VisitFilter selected;
  final int total;
  final int unsynced;
  final int synced;
  final ValueChanged<_VisitFilter> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        _FilterPill(
          label: 'All ($total)',
          selected: selected == _VisitFilter.all,
          onTap: () => onSelected(_VisitFilter.all),
        ),
        const SizedBox(width: AppSpacing.gapSmall),
        _FilterPill(
          label: 'Needs sync ($unsynced)',
          selected: selected == _VisitFilter.needsSync,
          onTap: () => onSelected(_VisitFilter.needsSync),
        ),
        const SizedBox(width: AppSpacing.gapSmall),
        _FilterPill(
          label: 'Synced ($synced)',
          selected: selected == _VisitFilter.synced,
          onTap: () => onSelected(_VisitFilter.synced),
        ),
      ],
    ),
  );
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      shape: const StadiumBorder(),
      showCheckmark: false,
      side: BorderSide(
        color: selected ? colors.primary : colors.outlineVariant,
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit, required this.onTap});

  final Visit visit;
  final VoidCallback onTap;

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
    final textTheme = theme.textTheme;
    final note = visit.note;
    final photoPath = visit.photoPath;
    final statusColor = switch (visit.syncStatus) {
      VisitSyncStatus.pending => colors.pending,
      VisitSyncStatus.synced => colors.synced,
      VisitSyncStatus.failed => colors.syncFailed,
    };

    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.corner,
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.gapMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  visit.shopName,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  visit.outcome,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurface,
                                  ),
                                ),
                                if (note != null && note.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    note,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (photoPath != null && photoPath.isNotEmpty) ...[
                            const SizedBox(width: AppSpacing.gapMedium),
                            _VisitThumbnail(path: photoPath),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gapSmall + 4),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatTime(visit.createdAt),
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          _SyncStatusBadge(status: visit.syncStatus),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VisitThumbnail extends StatelessWidget {
  const _VisitThumbnail({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    if (!file.existsSync()) return const _MissingPhotoChip();
    return ClipRRect(
      borderRadius: AppRadius.corner,
      child: Image.file(
        file,
        width: 68,
        height: 68,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _MissingPhotoChip(),
      ),
    );
  }
}

class _MissingPhotoChip extends StatelessWidget {
  const _MissingPhotoChip();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 84,
      height: 68,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: AppRadius.corner,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 2),
          Text(
            'Photo unavailable',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitDetailSheet extends StatelessWidget {
  const _VisitDetailSheet({required this.visit});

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
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gapLarge,
          0,
          AppSpacing.gapLarge,
          AppSpacing.gapLarge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(visit.shopName, style: theme.textTheme.titleLarge),
                ),
                _SyncStatusBadge(status: visit.syncStatus),
              ],
            ),
            const SizedBox(height: AppSpacing.gapSmall),
            Text(
              'Logged at $time · ${visit.outcome}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.gapMedium),
              Container(
                padding: const EdgeInsets.all(AppSpacing.gapMedium),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: AppRadius.corner,
                ),
                child: Text(note, style: theme.textTheme.bodyMedium),
              ),
            ],
            if (photoPath != null && photoPath.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.gapMedium),
              _FullVisitPhoto(path: photoPath),
            ],
            if (visit.syncStatus != VisitSyncStatus.synced) ...[
              const SizedBox(height: AppSpacing.gapLarge),
              FilledButton.icon(
                style: FilledButton.styleFrom(shape: const StadiumBorder()),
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
          ],
        ),
      ),
    );
  }
}

class _FullVisitPhoto extends StatelessWidget {
  const _FullVisitPhoto({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    if (!file.existsSync()) {
      return const _MissingPhotoChip();
    }
    return ClipRRect(
      borderRadius: AppRadius.corner,
      child: Image.file(
        file,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _MissingPhotoChip(),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.action,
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
        padding: const EdgeInsets.all(AppSpacing.gapLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: iconColor),
            ),
            const SizedBox(height: AppSpacing.gapMedium),
            Text(
              title,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.gapSmall),
              Text(
                subtitle!,
                style: textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.gapLarge),
              action!,
            ],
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
        borderRadius: const BorderRadius.all(Radius.circular(99)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gapSmall + 2,
          vertical: AppSpacing.gapSmall / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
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
