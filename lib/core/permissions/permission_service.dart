import 'package:permission_handler/permission_handler.dart';

/// Centralizes OS runtime permission checks and requests.
abstract interface class PermissionService {
  Future<bool> requestCameraAccess();
}

final class DevicePermissionService implements PermissionService {
  const DevicePermissionService();

  @override
  Future<bool> requestCameraAccess() async {
    final status = await Permission.camera.status;
    if (status.isGranted || status.isLimited) return true;
    final requested = await Permission.camera.request();
    return requested.isGranted || requested.isLimited;
  }
}
