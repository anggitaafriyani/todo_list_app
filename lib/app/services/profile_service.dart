import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile_model.dart';

class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // collection: user_profiles/{uid}
  final String _collection = 'user_profiles';

  Stream<UserProfileModel?> streamProfile(String uid) {
    if (uid.isEmpty) return const Stream.empty();

    return _db.collection(_collection).doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserProfileModel.fromMap(doc.data() as Map<String, dynamic>, uid);
    });
  }

  Future<void> upsertProfile({
    required String uid,
    required String displayName,
    required String address,
    required String phone,
    required String photoUrl,
  }) async {
    if (uid.isEmpty) return;

    final data = {
      'display_name': displayName,
      'address': address,
      'phone': phone,
      'photo_url': photoUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _db
        .collection(_collection)
        .doc(uid)
        .set(data, SetOptions(merge: true));
  }
}
