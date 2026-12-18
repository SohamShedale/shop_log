import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/constants/app_enums.dart';

class PhotoSourceSheet extends StatelessWidget {
  const PhotoSourceSheet({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.camera_alt_outlined),
          title: const Text('Take photo'),
          onTap: () => Navigator.of(context).pop(VisitPhotoSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: const Text('Choose from gallery'),
          onTap: () => Navigator.of(context).pop(VisitPhotoSource.gallery),
        ),
      ],
    ),
  );
}
