/// Source for capturing or picking a shop-front photo.
enum VisitPhotoSource { camera, gallery }

/// Captures or picks a shop-front photo into app-managed storage.
///
/// Returns the persisted file path, or `null` when cancelled or denied.
abstract interface class VisitPhotoCapturer {
  Future<String?> capturePhoto({
    VisitPhotoSource source = VisitPhotoSource.camera,
  });
}
