import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/startup_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badge.dart';

class CompanyDetailScreen extends ConsumerWidget {
  final String startupId;
  const CompanyDetailScreen({super.key, required this.startupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startupAsync = ref.watch(startupByIdProvider(startupId));

    return Scaffold(
      appBar: AppBar(title: const Text('About the Startup')),
      body: startupAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (startup) {
          if (startup == null) {
            return const Center(child: Text('Startup not found.'));
          }
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.surfaceElevated,
                  child: Text(
                    startup.name.isNotEmpty ? startup.name[0].toUpperCase() : '?',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 12),
                Text(startup.name, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(startup.industry, style: Theme.of(context).textTheme.bodySmall),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(status: startup.verified ? 'verified' : 'unverified'),
                  ],
                ),
                const SizedBox(height: 20),
                Text('About', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text(startup.description, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          );
        },
      ),
    );
  }
}
