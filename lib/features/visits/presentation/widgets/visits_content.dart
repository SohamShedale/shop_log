import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';
import 'package:shop_log/features/visits/presentation/widgets/filtered_empty_state.dart';
import 'package:shop_log/features/visits/presentation/widgets/visit_card.dart';
import 'package:shop_log/features/visits/presentation/widgets/visit_filter_bar.dart';

class VisitsContent extends StatelessWidget {
  const VisitsContent({
    required this.visits,
    required this.filter,
    required this.onFilterChanged,
    super.key,
  });

  final List<Visit> visits;
  final VisitListFilter filter;
  final ValueChanged<VisitListFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final syncedCount = visits
        .where((v) => v.syncStatus == VisitSyncStatus.synced)
        .length;
    final unsyncedCount = visits.length - syncedCount;
    final filtered = switch (filter) {
      VisitListFilter.all => visits,
      VisitListFilter.needsSync =>
        visits.where((v) => v.syncStatus != VisitSyncStatus.synced).toList(),
      VisitListFilter.synced =>
        visits.where((v) => v.syncStatus == VisitSyncStatus.synced).toList(),
    };

    return RefreshIndicator(
      onRefresh: () async {
        context.read<TodayVisitsBloc>().add(const TodayVisitsRefreshed());
      },
      child: ListView(
        padding: AppDimensions.listPadding,
        children: [
          VisitFilterBar(
            selected: filter,
            total: visits.length,
            unsynced: unsyncedCount,
            synced: syncedCount,
            onSelected: onFilterChanged,
          ),
          const SizedBox(height: AppDimensions.gapMedium),
          if (filtered.isEmpty)
            FilteredEmptyState(filter: filter)
          else
            for (var i = 0; i < filtered.length; i++) ...[
              VisitCard(visit: filtered[i]),
              if (i < filtered.length - 1)
                const SizedBox(height: AppDimensions.gap12),
            ],
        ],
      ),
    );
  }
}
