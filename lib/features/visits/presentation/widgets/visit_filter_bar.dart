import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/presentation/widgets/visit_filter_pill.dart';

class VisitFilterBar extends StatelessWidget {
  const VisitFilterBar({
    required this.selected,
    required this.total,
    required this.unsynced,
    required this.synced,
    required this.onSelected,
    super.key,
  });

  final VisitListFilter selected;
  final int total;
  final int unsynced;
  final int synced;
  final ValueChanged<VisitListFilter> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: AppDimensions.gapSmall,
      children: [
        VisitFilterPill(
          label: 'All ($total)',
          selected: selected == VisitListFilter.all,
          onTap: () => onSelected(VisitListFilter.all),
        ),
        VisitFilterPill(
          label: 'Needs sync ($unsynced)',
          selected: selected == VisitListFilter.needsSync,
          onTap: () => onSelected(VisitListFilter.needsSync),
        ),
        VisitFilterPill(
          label: 'Synced ($synced)',
          selected: selected == VisitListFilter.synced,
          onTap: () => onSelected(VisitListFilter.synced),
        ),
      ],
    ),
  );
}
