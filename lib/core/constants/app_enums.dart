/// Synchronization status of a locally stored visit.
enum VisitSyncStatus { pending, synced, failed }

/// Result returned by a sync transport attempt.
enum VisitDeliveryResult { accepted, unavailable }

/// Media source for attaching a shop-front photo.
enum VisitPhotoSource { camera, gallery }

/// Active filter for today's visits list.
enum VisitListFilter { all, needsSync, synced }

/// Submission lifecycle state of the visit form.
enum VisitFormState { initial, saving, saved, failure }
