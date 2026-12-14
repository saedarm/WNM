import '../models/wing_experience.dart';
import 'local_database.dart';
import 'cloud_repository.dart';

/// Orchestrates local SQLite and cloud Firestore operations.
/// Local is always the source of truth for the user's own data.
class WingRepository {
  final LocalDatabase _localDb = LocalDatabase();
  final CloudRepository _cloudRepo = CloudRepository();

  // --- Local operations (always work offline) ---

  Future<void> saveExperience(WingExperience exp) async {
    await _localDb.saveExperience(exp);
  }

  Future<void> updateExperience(WingExperience exp) async {
    await _localDb.updateExperience(exp);
    // If published, also update the cloud copy
    if (exp.isPublished && exp.firestoreId != null) {
      try {
        await _cloudRepo.updatePublished(exp.firestoreId!, exp);
      } catch (_) {
        // Offline - cloud update will be stale until next publish
      }
    }
  }

  Future<void> deleteExperience(WingExperience exp) async {
    // If published, remove from cloud first
    if (exp.isPublished && exp.firestoreId != null) {
      try {
        await _cloudRepo.unpublishExperience(exp.firestoreId!);
        // Delete cloud photos
        for (final url in exp.photoUrls) {
          await _cloudRepo.deletePhoto(url);
        }
      } catch (_) {
        // Offline - orphaned cloud doc will remain
      }
    }
    await _localDb.deleteExperience(exp.id);
  }

  Future<WingExperience?> getExperience(String id) async {
    return _localDb.getExperience(id);
  }

  Future<List<WingExperience>> getUserExperiences(String userId) async {
    return _localDb.getUserExperiences(userId);
  }

  // --- Publish / Unpublish ---

  /// Publish a local experience to the public feed.
  /// Uploads photos and writes to Firestore.
  Future<WingExperience> publishExperience(WingExperience exp) async {
    final firestoreId = await _cloudRepo.publishExperience(exp);
    await _localDb.markPublished(exp.id, firestoreId);
    // Return updated experience
    return exp.copyWith(
      isPublished: true,
      firestoreId: firestoreId,
      publishedAt: DateTime.now(),
    );
  }

  /// Remove from the public feed but keep locally
  Future<WingExperience> unpublishExperience(WingExperience exp) async {
    if (exp.firestoreId != null) {
      await _cloudRepo.unpublishExperience(exp.firestoreId!);
    }
    await _localDb.markUnpublished(exp.id);
    return exp.copyWith(
      isPublished: false,
      firestoreId: null,
      publishedAt: null,
    );
  }

  // --- Public feed (cloud reads) ---

  Stream<List<WingExperience>> getPublicFeed() {
    return _cloudRepo.getPublicFeed();
  }

  Future<List<WingExperience>> fetchAllPublic() {
    return _cloudRepo.fetchAllPublic();
  }
}
