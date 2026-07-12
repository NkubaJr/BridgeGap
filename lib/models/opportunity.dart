import 'package:cloud_firestore/cloud_firestore.dart';

class Opportunity {
  final String id;
  final String startupId;
  final String startupName;
  final String title;
  final String description;
  final List<String> skillsNeeded;
  final String type;
  final String location;
  final String compensationType; // Paid, Unpaid
  final String compensationDetails;
  final String status;
  final DateTime createdAt;

  Opportunity({
    required this.id,
    required this.startupId,
    required this.startupName,
    required this.title,
    required this.description,
    required this.skillsNeeded,
    required this.type,
    required this.location,
    required this.compensationType,
    required this.compensationDetails,
    required this.status,
    required this.createdAt,
  });

  factory Opportunity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Opportunity(
      id: doc.id,
      startupId: data['startupId'] ?? '',
      startupName: data['startupName'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      skillsNeeded: List<String>.from(data['skillsNeeded'] ?? []),
      type: data['type'] ?? 'Internship',
      location: data['location'] ?? '',
      compensationType: data['compensationType'] ?? 'Unpaid',
      compensationDetails: data['compensationDetails'] ?? '',
      status: data['status'] ?? 'open',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startupId': startupId,
      'startupName': startupName,
      'title': title,
      'description': description,
      'skillsNeeded': skillsNeeded,
      'type': type,
      'location': location,
      'compensationType': compensationType,
      'compensationDetails': compensationDetails,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
