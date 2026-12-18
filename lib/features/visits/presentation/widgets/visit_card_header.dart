import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/presentation/widgets/missing_photo_chip.dart';
import 'package:shop_log/features/visits/presentation/widgets/visit_photo_view.dart';

class VisitCardHeader extends StatelessWidget {
  const VisitCardHeader({required this.visit, super.key});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final note = visit.note;
    final photoPath = visit.photoPath;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimensions.gapMedium,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppDimensions.gap4,
            children: [
              Text(visit.shopName, style: textTheme.titleMedium),
              Text(
                visit.outcome,
                style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
              ),
              if (note != null && note.isNotEmpty)
                Text(
                  note,
                  maxLines: AppDimensions.notePreviewMaxLines,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (photoPath != null && photoPath.isNotEmpty)
          VisitPhotoView(
            path: photoPath,
            width: AppDimensions.thumbnailWidth,
            height: AppDimensions.thumbnailHeight,
            fallback: const MissingPhotoChip(),
          ),
      ],
    );
  }
}
