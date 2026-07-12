import 'package:cloud_firestore/cloud_firestore.dart';

class Application {
  final String id;
  final String oppId;
  final String oppTitle;
  final String studentUid;
  final String studentName;
  final String studentEmail;
  final String studentPhotoUrl;
  final String startupId;
  final String status;
  final String note;
  final String linkedinUrl;
  final String about;
  final List<String> skills;
  final DateTime appliedAt;

  Application({
    required this.id,
    required this.oppId,
    required this.oppTitle,
    required this.studentUid,
    required this.studentName,
    required this.studentEmail,
    required this.studentPhotoUrl,
    required this.startupId,
    required this.status,
    required this.note,
    required this.linkedinUrl,
    required this.about,
    required this.skills,
    required this.appliedAt,
  });

  factory Application.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Application(
      id: doc.id,
      oppId: data['oppId'] ?? '',
      oppTitle: data['oppTitle'] ?? '',
      studentUid: data['studentUid'] ?? '',
      studentName: data['studentName'] ?? '',
      studentEmail: data['studentEmail'] ?? '',
      studentPhotoUrl: data['studentPhotoUrl'] ?? '',
      startupId: data['startupId'] ?? '',
      status: data['status'] ?? 'pending',
      note: data['note'] ?? '',
      linkedinUrl: data['linkedinUrl'] ?? '',
      about: data['about'] ?? '',
      skills: List<String>.from(data['skills'] ?? []),
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'oppId': oppId,
      'oppTitle': oppTitle,
      'studentUid': studentUid,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'studentPhotoUrl': studentPhotoUrl,
      'startupId': startupId,
      'status': status,
      'note': note,
      'linkedinUrl': linkedinUrl,
      'about': about,
      'skills': skills,
      'appliedAt': Timestamp.fromDate(appliedAt),
    };
  }
}
