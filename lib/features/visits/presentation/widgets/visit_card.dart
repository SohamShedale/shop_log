import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/theme/tokens/app_colors.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';
import 'package:shop_log/features/visits/presentation/widgets/visit_card_footer.dart';
import 'package:shop_log/features/visits/presentation/widgets/visit_card_header.dart';
import 'package:shop_log/features/visits/presentation/widgets/visit_detail_sheet.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({required this.visit, super.key});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final statusColor = switch (visit.syncStatus) {
      VisitSyncStatus.pending => colors.pending,
      VisitSyncStatus.synced => colors.synced,
      VisitSyncStatus.failed => colors.syncFailed,
    };

    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: AppDimensions.corner,
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          final bloc = context.read<TodayVisitsBloc>();
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: VisitDetailSheet(visit: visit),
            ),
          );
        },
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: AppDimensions.statusRailWidth, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.gapMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppDimensions.gap12,
                    children: [
                      VisitCardHeader(visit: visit),
                      VisitCardFooter(visit: visit),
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
