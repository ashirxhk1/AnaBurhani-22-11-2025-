import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { superAdmin, murshid, mureed }

enum UserStatus { pending, approved, rejected }

class AppUser {
  final String id;
  final String name;
  final String email;
  final String? photoURL;
  final UserRole role;
  final UserStatus status;
  final String? murshidId;
  final String? fcmToken;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.photoURL,
    required this.role,
    required this.status,
    this.murshidId,
    this.fcmToken,
  });

  String get displayName => name;

  factory AppUser.fromMap(Map<String, dynamic> data, String id) {
    return AppUser(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      photoURL: data['photoURL'],
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${data['role']}',
        orElse: () => UserRole.mureed,
      ),
      status: UserStatus.values.firstWhere(
        (e) => e.toString() == 'UserStatus.${data['status']}',
        orElse: () => UserStatus.pending,
      ),
      murshidId: data['murshidId'],
      fcmToken: data['fcmToken'],
    );
  }

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    return AppUser.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'photoURL': photoURL,
      'role': role.toString().split('.').last,
      'status': status.toString().split('.').last,
      'murshidId': murshidId,
      'fcmToken': fcmToken,
    };
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? photoURL,
    UserRole? role,
    UserStatus? status,
    String? murshidId,
    String? fcmToken,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoURL: photoURL ?? this.photoURL,
      role: role ?? this.role,
      status: status ?? this.status,
      murshidId: murshidId ?? this.murshidId,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
