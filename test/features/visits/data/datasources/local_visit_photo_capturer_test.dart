import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/core/permissions/permission_service.dart';
import 'package:shop_log/features/visits/data/datasources/local_visit_photo_capturer.dart';
import 'package:shop_log/features/visits/domain/services/visit_photo_capturer.dart';

class _PermissionService extends Mock implements PermissionService {}

void main() {
  late _PermissionService permissions;
  late Directory tempDir;

  setUp(() async {
    permissions = _PermissionService();
    tempDir = await Directory.systemTemp.createTemp('shoplog_photo_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('returns null when camera permission is denied', () async {
    when(() => permissions.requestCameraAccess()).thenAnswer((_) async => false);
    var pickerCalled = false;
    final capturer = LocalVisitPhotoCapturer(
      permissions,
      pickPhoto: (_) async {
        pickerCalled = true;
        return null;
      },
      directoryProvider: () async => tempDir,
    );

    expect(await capturer.capturePhoto(), isNull);
    expect(pickerCalled, isFalse);
  });

  test('returns null when user cancels camera capture', () async {
    when(() => permissions.requestCameraAccess()).thenAnswer((_) async => true);
    final capturer = LocalVisitPhotoCapturer(
      permissions,
      pickPhoto: (_) async => null,
      directoryProvider: () async => tempDir,
    );

    expect(await capturer.capturePhoto(), isNull);
  });

  test('copies captured photo into app-managed directory', () async {
    when(() => permissions.requestCameraAccess()).thenAnswer((_) async => true);
    final source = File('${tempDir.path}/camera_capture.jpg');
    await source.writeAsBytes([1, 2, 3, 4]);

    final capturer = LocalVisitPhotoCapturer(
      permissions,
      pickPhoto: (_) async => XFile(source.path),
      directoryProvider: () async => tempDir,
    );

    final savedPath = await capturer.capturePhoto();
    expect(savedPath, isNotNull);
    expect(savedPath, startsWith('${tempDir.path}/visit_photos/'));
    expect(savedPath, endsWith('.jpg'));
    expect(await File(savedPath!).readAsBytes(), [1, 2, 3, 4]);
  });

  test(
    'picks photo from gallery without requesting camera permission',
    () async {
      final source = File('${tempDir.path}/gallery_pick.png');
      await source.writeAsBytes([5, 6, 7]);
      VisitPhotoSource? capturedSource;

      final capturer = LocalVisitPhotoCapturer(
        permissions,
        pickPhoto: (photoSource) async {
          capturedSource = photoSource;
          return XFile(source.path);
        },
        directoryProvider: () async => tempDir,
      );

      final savedPath = await capturer.capturePhoto(
        source: VisitPhotoSource.gallery,
      );
      expect(capturedSource, VisitPhotoSource.gallery);
      expect(savedPath, endsWith('.png'));
      expect(await File(savedPath!).readAsBytes(), [5, 6, 7]);
      verifyNever(() => permissions.requestCameraAccess());
    },
  );
}
