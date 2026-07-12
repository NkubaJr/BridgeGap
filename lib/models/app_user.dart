import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { student, startup }

UserRole userRoleFromString(String value) {
  return value == 'startup' ? UserRole.startup : UserRole.student;
}

String userRoleToString(UserRole role) {
  return role == UserRole.startup ? 'startup' : 'student';
}

class AppUser {
  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final String about;
  final List<String> skills;
  final String linkedinUrl;
  final String photoUrl;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    required this.about,
    required this.skills,
    required this.linkedinUrl,
    required this.photoUrl,
    required this.createdAt,
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: userRoleFromString(data['role'] ?? 'student'),
      about: data['about'] ?? '',
      skills: List<String>.from(data['skills'] ?? []),
      linkedinUrl: data['linkedinUrl'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'role': userRoleToString(role),
      'about': about,
      'skills': skills,
      'linkedinUrl': linkedinUrl,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
