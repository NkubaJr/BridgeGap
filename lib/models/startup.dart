import 'package:cloud_firestore/cloud_firestore.dart';

class Startup {
  final String id;
  final String ownerUid;
  final String name;
  final String description;
  final String industry;
  final bool verified;
  final DateTime createdAt;

  Startup({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.description,
    required this.industry,
    required this.verified,
    required this.createdAt,
  });

  factory Startup.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Startup(
      id: doc.id,
      ownerUid: data['ownerUid'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      industry: data['industry'] ?? '',
      verified: data['verified'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'name': name,
      'description': description,
      'industry': industry,
      'verified': verified,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
