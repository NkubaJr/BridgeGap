import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/opportunity.dart';
import 'auth_provider.dart';

String bookmarkDocId(String uid, String oppId) => '${uid}_$oppId';

final myBookmarkIdsProvider = StreamProvider<Set<String>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(<String>{});
      return ref
          .watch(firestoreProvider)
          .collection('bookmarks')
          .where('studentUid', isEqualTo: user.uid)
          .snapshots()
          .map((snap) => snap.docs.map((d) => d.data()['oppId'] as String).toSet());
    },
    loading: () => Stream.value(<String>{}),
    error: (_, __) => Stream.value(<String>{}),
  );
});

final myBookmarkedOpportunitiesProvider = StreamProvider<List<Opportunity>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(<Opportunity>[]);
      return ref
          .watch(firestoreProvider)
          .collection('bookmarks')
          .where('studentUid', isEqualTo: user.uid)
          .snapshots()
          .asyncMap((snap) async {
        final oppIds = snap.docs.map((d) => d.data()['oppId'] as String).toList();
        if (oppIds.isEmpty) return <Opportunity>[];
        final firestore = ref.read(firestoreProvider);
        final opps = <Opportunity>[];
        for (final id in oppIds) {
          final doc = await firestore.collection('opportunities').doc(id).get();
          if (doc.exists) opps.add(Opportunity.fromFirestore(doc));
        }
        return opps;
      });
    },
    loading: () => Stream.value(<Opportunity>[]),
    error: (_, __) => Stream.value(<Opportunity>[]),
  );
});

class BookmarkController {
  final Ref ref;
  BookmarkController(this.ref);

  Future<void> toggleBookmark(String oppId) async {
    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) return;
    final firestore = ref.read(firestoreProvider);
    final docId = bookmarkDocId(user.uid, oppId);
    final docRef = firestore.collection('bookmarks').doc(docId);
    final existing = await docRef.get();
    if (existing.exists) {
      await docRef.delete();
    } else {
      await docRef.set({'studentUid': user.uid, 'oppId': oppId});
    }
  }
}

final bookmarkControllerProvider =
    Provider<BookmarkController>((ref) => BookmarkController(ref));
