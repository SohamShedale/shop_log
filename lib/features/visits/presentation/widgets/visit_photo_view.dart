import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

class VisitPhotoView extends StatelessWidget {
  const VisitPhotoView({
    required this.path,
    required this.height,
    required this.fallback,
    this.width = double.infinity,
    super.key,
  });

  final String path;
  final double height;
  final double width;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    if (!file.existsSync()) return fallback;
    return ClipRRect(
      borderRadius: AppDimensions.corner,
      child: Image.file(
        file,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
