/// Captures a shop-front photo into app-managed storage.
///
/// Returns the persisted file path, or `null` when cancelled or denied.
abstract interface class VisitPhotoCapturer {
  Future<String?> capturePhoto();
}
