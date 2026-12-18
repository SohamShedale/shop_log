import 'package:material_ui/material_ui.dart';
import 'package:shop_log/features/visits/presentation/widgets/attached_photo_preview.dart';
import 'package:shop_log/features/visits/presentation/widgets/empty_photo_prompt.dart';

class PhotoAttachmentCard extends StatelessWidget {
  const PhotoAttachmentCard({
    required this.photoPath,
    required this.busy,
    required this.onCapture,
    required this.onRemove,
    super.key,
  });

  final String? photoPath;
  final bool busy;
  final VoidCallback onCapture;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => photoPath == null
      ? EmptyPhotoPrompt(busy: busy, onTap: onCapture)
      : AttachedPhotoPreview(
          photoPath: photoPath!,
          busy: busy,
          onRetake: onCapture,
          onRemove: onRemove,
        );
}
