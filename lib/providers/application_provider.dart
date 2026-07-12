import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/application.dart';
import 'auth_provider.dart';

final myApplicationsProvider = StreamProvider<List<Application>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(<Application>[]);
      return ref
          .watch(firestoreProvider)
          .collection('applications')
          .where('studentUid', isEqualTo: user.uid)
          .orderBy('appliedAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs.map((d) => Application.fromFirestore(d)).toList());
    },
    loading: () => Stream.value(<Application>[]),
    error: (_, __) => Stream.value(<Application>[]),
  );
});

final applicantsForOpportunityProvider =
    StreamProvider.family<List<Application>, String>((ref, oppId) {
  return ref
      .watch(firestoreProvider)
      .collection('applications')
      .where('oppId', isEqualTo: oppId)
      .orderBy('appliedAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Application.fromFirestore(d)).toList());
});

final hasAppliedProvider = StreamProvider.family<bool, String>((ref, oppId) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(false);
      return ref
          .watch(firestoreProvider)
          .collection('applications')
          .where('oppId', isEqualTo: oppId)
          .where('studentUid', isEqualTo: user.uid)
          .snapshots()
          .map((snap) => snap.docs.isNotEmpty);
    },
    loading: () => Stream.value(false),
    error: (_, __) => Stream.value(false),
  );
});

class ApplicationController {
  final Ref ref;
  ApplicationController(this.ref);

  Future<String?> apply({
    required String oppId,
    required String oppTitle,
    required String startupId,
    required String note,
    required String linkedinUrl,
  }) async {
    try {
      final user = ref.read(firebaseAuthProvider).currentUser;
      if (user == null) return 'You must be logged in.';

      if (note.trim().length < 300) {
        return 'Your motivation letter must be at least 300 characters.';
      }
      if (linkedinUrl.trim().isEmpty) {
        return 'Please add your LinkedIn profile link.';
      }

      final firestore = ref.read(firestoreProvider);

      final existing = await firestore
          .collection('applications')
          .where('oppId', isEqualTo: oppId)
          .where('studentUid', isEqualTo: user.uid)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        return 'You already applied to this opportunity.';
      }

      final appUser = ref.read(currentAppUserProvider).value;

      await firestore.collection('applications').add({
        'oppId': oppId,
        'oppTitle': oppTitle,
        'studentUid': user.uid,
        'studentName': appUser?.name ?? 'Student',
        'studentEmail': appUser?.email ?? '',
        'studentPhotoUrl': appUser?.photoUrl ?? '',
        'startupId': startupId,
        'status': 'pending',
        'note': note.trim(),
        'linkedinUrl': linkedinUrl.trim(),
        'about': appUser?.about ?? '',
        'skills': appUser?.skills ?? [],
        'appliedAt': DateTime.now(),
      });
      return null;
    } catch (e) {
      return 'Failed to submit application: $e';
    }
  }

  Future<void> updateStatus(String applicationId, String status) async {
    await ref.read(firestoreProvider).collection('applications').doc(applicationId).update({
      'status': status,
    });
  }
}

final applicationControllerProvider =
    Provider<ApplicationController>((ref) => ApplicationController(ref));
