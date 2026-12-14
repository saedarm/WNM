import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../models/wing_experience.dart';

class CloudRepository {
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  CollectionReference get _publicCol =>
      _firestore.collection('public_experiences');

  // --- Public feed ---

  /// Stream of all published experiences, newest first
  Stream<List<WingExperience>> getPublicFeed() {
    return _publicCol
        .orderBy('published_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => WingExperience.fromFirestoreDoc(doc))
            .toList());
  }

  /// One-time fetch of all published experiences (for map)
  Future<List<WingExperience>> fetchAllPublic() async {
    final snap = await _publicCol.orderBy('published_at', descending: true).get();
    return snap.docs.map((doc) => WingExperience.fromFirestoreDoc(doc)).toList();
  }

  // --- Publish / Unpublish ---

  /// Upload photos and publish experience to Firestore.
  /// Returns the Firestore document ID.
  Future<String> publishExperience(WingExperience exp) async {
    // Upload any local photos first
    final uploadedUrls = <String>[...exp.photoUrls];
    for (final localPath in exp.photoLocalPaths) {
      if (localPath.startsWith('http')) {
        // Already a URL (re-publish case)
        if (!uploadedUrls.contains(localPath)) uploadedUrls.add(localPath);
        continue;
      }
      final file = File(localPath);
      if (await file.exists()) {
        final url = await uploadPhoto(file);
        uploadedUrls.add(url);
      }
    }

    final data = exp.copyWith(photoUrls: uploadedUrls).toFirestoreMap();
    final docRef = await _publicCol.add(data);
    return docRef.id;
  }

  /// Remove a published experience from Firestore
  Future<void> unpublishExperience(String firestoreId) async {
    await _publicCol.doc(firestoreId).delete();
  }

  /// Update an already-published experience
  Future<void> updatePublished(String firestoreId, WingExperience exp) async {
    // Re-upload any new local photos
    final uploadedUrls = <String>[...exp.photoUrls];
    for (final localPath in exp.photoLocalPaths) {
      if (localPath.startsWith('http')) {
        if (!uploadedUrls.contains(localPath)) uploadedUrls.add(localPath);
        continue;
      }
      final file = File(localPath);
      if (await file.exists()) {
        final url = await uploadPhoto(file);
        uploadedUrls.add(url);
      }
    }

    final data = exp.copyWith(photoUrls: uploadedUrls).toFirestoreMap();
    data.remove('published_at'); // Don't overwrite original publish time
    await _publicCol.doc(firestoreId).update(data);
  }

  // --- Photo storage ---

  Future<String> uploadPhoto(File file) async {
    final fileName = '${_uuid.v4()}.jpg';
    final ref = _storage.ref('wing_photos/$fileName');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  Future<void> deletePhoto(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // Photo may already be deleted
    }
  }
}
