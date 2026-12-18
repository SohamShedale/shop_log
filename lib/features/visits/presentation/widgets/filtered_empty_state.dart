import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

class FilteredEmptyState extends StatelessWidget {
  const FilteredEmptyState({required this.filter, super.key});

  final VisitListFilter filter;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppDimensions.gapLarge),
    child: Center(
      child: Text(
        filter == VisitListFilter.needsSync
            ? 'All visits are synced.'
            : 'No synced visits yet.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}
