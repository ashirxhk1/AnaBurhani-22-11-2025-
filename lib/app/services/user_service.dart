import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../models/app_user.dart';

class UserService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final CollectionReference _usersCollection = FirebaseFirestore.instance.collection('users');

  Future<AppUser?> getUserById(String uid) async {
    final doc = await _usersCollection.doc(uid).get();
    if (doc.exists) {
      return AppUser.fromFirestore(doc);
    }
    return null;
  }

  Future<void> updateUser(AppUser user) async {
    await _usersCollection.doc(user.id).update(user.toFirestore());
  }

  Stream<List<AppUser>> getUsersByRole(UserRole role, {UserStatus? status}) {
    Query query = _usersCollection
        .where('role', isEqualTo: role.toString().split('.').last);
    if (status != null) {
      query = query.where('status', isEqualTo: status.toString().split('.').last);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
    });
  }

  Stream<List<AppUser>> getApprovedMurshids() {
    return _usersCollection
        .where('role', isEqualTo: 'murshid')
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => AppUser.fromMap(d.data() as Map<String, dynamic>, d.id))
              .toList(),
        );
  }

  Future<String> uploadProfilePicture(String userId, File file) async {
    final ref = _storage.ref().child('profile_pictures').child('$userId.jpg');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    await _usersCollection.doc(userId).update(data);
  }

  Future<void> updateUserFcmToken(String userId, String token) async {
    await _usersCollection.doc(userId).update({'fcmToken': token});
  }

  Future<AppUser?> getUser(String uid) {
    return _usersCollection.doc(uid).get().then((doc) {
      if (doc.exists) {
        return AppUser.fromFirestore(doc);
      } else {
        return null;
      }
    });
  }
}
