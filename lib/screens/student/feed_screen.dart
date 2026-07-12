import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/application_provider.dart';
import '../../providers/opportunity_provider.dart';
import '../../widgets/opportunity_card.dart';
import 'opportunity_detail_screen.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final opportunitiesAsync = ref.watch(allOpportunitiesProvider);
    final myApplications = ref.watch(myApplicationsProvider).value ?? [];
    final appliedOppIds = myApplications.map((a) => a.oppId).toSet();

    return Scaffold(
      appBar: AppBar(title: const Text('BridgeGap')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search opportunities...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: opportunitiesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (opportunities) {
                final filtered = _searchQuery.isEmpty
                    ? opportunities
                    : opportunities.where((o) =>
                        o.title.toLowerCase().contains(_searchQuery) ||
                        o.startupName.toLowerCase().contains(_searchQuery) ||
                        o.skillsNeeded.any((s) => s.toLowerCase().contains(_searchQuery))).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No opportunities found.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final opp = filtered[index];
                    return OpportunityCard(
                      opportunity: opp,
                      hasApplied: appliedOppIds.contains(opp.id),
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
          ),
        ],
      ),
    );
  }
}
