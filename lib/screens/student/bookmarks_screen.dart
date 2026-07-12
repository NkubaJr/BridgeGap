import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/bookmark_provider.dart';
import '../../widgets/opportunity_card.dart';
import 'opportunity_detail_screen.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(myBookmarkedOpportunitiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: bookmarksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (opportunities) {
          if (opportunities.isEmpty) {
            return const Center(child: Text('No bookmarks yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: opportunities.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final opp = opportunities[index];
              return OpportunityCard(
                opportunity: opp,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => OpportunityDetailScreen(opportunity: opp)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
