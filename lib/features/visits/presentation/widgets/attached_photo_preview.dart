import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/presentation/widgets/visit_photo_view.dart';

class AttachedPhotoPreview extends StatelessWidget {
  const AttachedPhotoPreview({
    required this.photoPath,
    required this.busy,
    required this.onRetake,
    required this.onRemove,
    super.key,
  });

  final String photoPath;
  final bool busy;
  final VoidCallback onRetake;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.gapSmall,
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            VisitPhotoView(
              path: photoPath,
              height: AppDimensions.previewPhotoHeight,
              fallback: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: AppDimensions.corner,
                ),
                child: const SizedBox(
                  height: AppDimensions.previewPhotoHeight,
                  child: Center(child: Text('Preview unavailable')),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.gapSmall),
              child: IconButton.filledTonal(
                onPressed: busy ? null : onRemove,
                tooltip: 'Remove photo',
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(shape: AppDimensions.pillShape),
            onPressed: busy ? null : onRetake,
            icon: const Icon(
              Icons.add_a_photo_outlined,
              size: AppDimensions.iconStandard,
            ),
            label: const Text('Retake shop photo'),
          ),
        ),
      ],
    );
  }
}
