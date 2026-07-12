import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/startup.dart';
import 'auth_provider.dart';

final myStartupProvider = StreamProvider<Startup?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref
          .watch(firestoreProvider)
          .collection('startups')
          .where('ownerUid', isEqualTo: user.uid)
          .limit(1)
          .snapshots()
          .map((snap) => snap.docs.isEmpty ? null : Startup.fromFirestore(snap.docs.first));
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// Fetches a single startup profile by its document ID. Used on the
/// student side to show "about the company" underneath an opportunity.
final startupByIdProvider = StreamProvider.family<Startup?, String>((ref, startupId) {
  return ref
      .watch(firestoreProvider)
      .collection('startups')
      .doc(startupId)
      .snapshots()
      .map((doc) => doc.exists ? Startup.fromFirestore(doc) : null);
});

class StartupController {
  final Ref ref;
  StartupController(this.ref);

  Future<String?> createOrUpdateStartup({
    String? existingId,
    required String name,
    required String description,
    required String industry,
  }) async {
    try {
      final user = ref.read(firebaseAuthProvider).currentUser;
      if (user == null) return 'You must be logged in.';

      final firestore = ref.read(firestoreProvider);

      if (existingId != null) {
        await firestore.collection('startups').doc(existingId).update({
          'name': name,
          'description': description,
          'industry': industry,
        });
      } else {
        await firestore.collection('startups').add({
          'ownerUid': user.uid,
          'name': name,
          'description': description,
          'industry': industry,
          'verified': false,
          'createdAt': DateTime.now(),
        });
      }
      return null;
    } catch (e) {
      return 'Failed to save startup profile: $e';
    }
  }
}

final startupControllerProvider = Provider<StartupController>((ref) => StartupController(ref));
