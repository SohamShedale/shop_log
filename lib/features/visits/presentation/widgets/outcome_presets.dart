import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

class OutcomePresets extends StatelessWidget {
  const OutcomePresets({
    required this.selectedOutcome,
    required this.enabled,
    required this.onSelected,
    super.key,
  });

  static const _presets = [
    'Delivered stock',
    'Order placed',
    'Follow-up needed',
    'Shop closed',
  ];

  final String selectedOutcome;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppDimensions.gapSmall,
    runSpacing: AppDimensions.gap4,
    children: [
      for (final preset in _presets)
        ChoiceChip(
          label: Text(preset),
          selected: selectedOutcome == preset,
          shape: AppDimensions.pillShape,
          showCheckmark: false,
          onSelected: enabled ? (_) => onSelected(preset) : null,
        ),
    ],
  );
}
