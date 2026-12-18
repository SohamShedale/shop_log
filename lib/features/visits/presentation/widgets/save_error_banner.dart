import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

class SaveErrorBanner extends StatelessWidget {
  const SaveErrorBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: AppDimensions.corner,
        ),
        child: Padding(
          padding: AppDimensions.contentPadding,
          child: Row(
            spacing: AppDimensions.gapSmall,
            children: [
              Icon(
                Icons.error_outline,
                size: AppDimensions.iconAlert,
                color: colors.onErrorContainer,
              ),
              Expanded(
                child: Text(
                  'Couldn’t save this visit. Please try again.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onErrorContainer,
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
