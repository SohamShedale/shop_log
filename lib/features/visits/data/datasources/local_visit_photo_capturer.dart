import 'dart:io';
import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shop_log/core/permissions/permission_service.dart';
import 'package:shop_log/features/visits/domain/services/visit_photo_capturer.dart';

typedef PhotoPicker = Future<XFile?> Function();
typedef DirectoryProvider = Future<Directory> Function();

final class LocalVisitPhotoCapturer implements VisitPhotoCapturer {
  LocalVisitPhotoCapturer(
    this._permissions, {
    PhotoPicker? pickPhoto,
    DirectoryProvider? directoryProvider,
  }) : _pickPhoto = pickPhoto ?? _defaultPickPhoto,
       _directoryProvider =
           directoryProvider ?? getApplicationDocumentsDirectory;

  final PermissionService _permissions;
  final PhotoPicker _pickPhoto;
  final DirectoryProvider _directoryProvider;
  final Random _random = Random.secure();

  static Future<XFile?> _defaultPickPhoto() =>
      ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85);

  @override
  Future<String?> capturePhoto() async {
    final granted = await _permissions.requestCameraAccess();
    if (!granted) return null;

    final picked = await _pickPhoto();
    if (picked == null) return null;

    final root = await _directoryProvider();
    final photosDir = Directory('${root.path}/visit_photos');
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }

    final extension = _fileExtension(picked.path);
    final suffix = _random.nextInt(1 << 20).toRadixString(16);
    final fileName =
        'visit_${DateTime.now().microsecondsSinceEpoch}_$suffix$extension';
    final saved = await File(picked.path).copy('${photosDir.path}/$fileName');
    return saved.path;
  }

  static String _fileExtension(String path) {
    final dot = path.lastIndexOf('.');
    final slash = path.lastIndexOf('/');
    if (dot <= slash || dot == path.length - 1) return '.jpg';
    return path.substring(dot);
  }
}
