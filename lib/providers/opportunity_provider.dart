import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/opportunity.dart';
import 'auth_provider.dart';

final allOpportunitiesProvider = StreamProvider<List<Opportunity>>((ref) {
  return ref
      .watch(firestoreProvider)
      .collection('opportunities')
      .where('status', isEqualTo: 'open')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Opportunity.fromFirestore(d)).toList());
});

final opportunitiesByStartupProvider =
    StreamProvider.family<List<Opportunity>, String>((ref, startupId) {
  return ref
      .watch(firestoreProvider)
      .collection('opportunities')
      .where('startupId', isEqualTo: startupId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Opportunity.fromFirestore(d)).toList());
});

class OpportunityController {
  final Ref ref;
  OpportunityController(this.ref);

  Future<String?> postOpportunity({
    String? existingId,
    required String startupId,
    required String startupName,
    required String title,
    required String description,
    required List<String> skillsNeeded,
    required String type,
    required String location,
    required String compensationType,
    required String compensationDetails,
  }) async {
    try {
      final firestore = ref.read(firestoreProvider);
      if (existingId != null) {
        await firestore.collection('opportunities').doc(existingId).update({
          'title': title,
          'description': description,
          'skillsNeeded': skillsNeeded,
          'type': type,
          'location': location,
          'compensationType': compensationType,
          'compensationDetails': compensationDetails,
        });
      } else {
        await firestore.collection('opportunities').add({
          'startupId': startupId,
          'startupName': startupName,
          'title': title,
          'description': description,
          'skillsNeeded': skillsNeeded,
          'type': type,
          'location': location,
          'compensationType': compensationType,
          'compensationDetails': compensationDetails,
          'status': 'open',
          'createdAt': DateTime.now(),
        });
      }
      return null;
    } catch (e) {
      return 'Failed to save opportunity: $e';
    }
  }

  Future<void> deleteOpportunity(String id) async {
    await ref.read(firestoreProvider).collection('opportunities').doc(id).delete();
  }
}

final opportunityControllerProvider =
    Provider<OpportunityController>((ref) => OpportunityController(ref));
