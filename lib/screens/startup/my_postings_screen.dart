import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/opportunity_provider.dart';
import '../../providers/startup_provider.dart';
import '../../theme/app_colors.dart';
import '../../models/opportunity.dart';
import 'create_opportunity_screen.dart';
import 'applicants_screen.dart';

class MyPostingsScreen extends ConsumerWidget {
  const MyPostingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myStartup = ref.watch(myStartupProvider).value;

    if (myStartup == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final postingsAsync = ref.watch(opportunitiesByStartupProvider(myStartup.id));

    return Scaffold(
      appBar: AppBar(title: const Text('My Postings')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateOpportunityScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: postingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (postings) {
          if (postings.isEmpty) {
            return Center(
              child: Text(
                'No opportunities posted yet.\nTap + to post your first one.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: postings.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final opp = postings[index];
              return _PostingCard(opportunity: opp);
            },
          );
        },
      ),
    );
  }
}

class _PostingCard extends ConsumerWidget {
  final Opportunity opportunity;
  const _PostingCard({required this.opportunity});

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    return 'just now';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(opportunity.title, style: Theme.of(context).textTheme.titleMedium),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: AppColors.textSecondary),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CreateOpportunityScreen(existing: opportunity),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.rejected),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: AppColors.surface,
                        title: const Text('Delete opportunity?'),
                        content: const Text('This cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete', style: TextStyle(color: AppColors.rejected)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref.read(opportunityControllerProvider).deleteOpportunity(opportunity.id);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Posted ${_timeAgo(opportunity.createdAt)}', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ApplicantsScreen(opportunity: opportunity)),
                  );
                },
                icon: const Icon(Icons.people_outline, size: 18),
                label: const Text('View Applicants'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
