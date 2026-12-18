import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

class MissingPhotoChip extends StatelessWidget {
  const MissingPhotoChip({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: AppDimensions.missingChipWidth,
      height: AppDimensions.thumbnailHeight,
      padding: const EdgeInsets.all(AppDimensions.gap6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: AppDimensions.corner,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppDimensions.gap2,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: AppDimensions.iconStandard,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          Text(
            'Photo unavailable',
            textAlign: TextAlign.center,
            maxLines: AppDimensions.missingLabelMaxLines,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: AppDimensions.missingLabelFontSize,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
