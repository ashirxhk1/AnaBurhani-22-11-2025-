import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String mobileNumber,
    required UserRole role,
    String? murshidId,
  }) async {
    try {
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user;
      if (user != null) {
        final Map<String, dynamic> userData = {
          'name': name,
          'email': email,
          'mobileNumber': mobileNumber,
          'role': role.toString().split('.').last,
          'status': UserStatus.pending.toString().split('.').last,
        };
        if (murshidId != null) {
          userData['assignedMurshid'] = murshidId;
        }
        await _firestore.collection('users').doc(user.uid).set(userData);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> createSuperAdmin() async {
    try {
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: "anaburhanii@gmail.com",
        password: "Omim@1234",
      );
      final user = userCredential.user;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'name': 'Super Admin',
          'email': "anaburhanii@gmail.com",
          'role': 'superAdmin',
          'status': 'approved',
        });
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        // Super admin already exists, do nothing.
      } else {
        rethrow;
      }
    } catch (e) {
      rethrow;
    }
  }
}
