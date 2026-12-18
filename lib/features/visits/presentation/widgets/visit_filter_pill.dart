import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

class VisitFilterPill extends StatelessWidget {
  const VisitFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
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
      shape: AppDimensions.pillShape,
      showCheckmark: false,
      side: BorderSide(
        color: selected ? colors.primary : colors.outlineVariant,
      ),
    );
  }
}
