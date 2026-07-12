import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/opportunity.dart';
import '../../providers/application_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bookmark_provider.dart';
import '../../theme/app_colors.dart';
import 'company_detail_screen.dart';

const int kMinMotivationChars = 300;

class OpportunityDetailScreen extends ConsumerWidget {
  final Opportunity opportunity;
  const OpportunityDetailScreen({super.key, required this.opportunity});

  void _showApplyModal(BuildContext context, WidgetRef ref) {
    final appUser = ref.read(currentAppUserProvider).value;
    final profileLinkedin = appUser?.linkedinUrl ?? '';
    final noteController = TextEditingController();
    final linkedinController = TextEditingController(text: profileLinkedin);
    bool isSubmitting = false;
    String? error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            final charCount = noteController.text.trim().length;
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Applying to ${opportunity.title}', style: Theme.of(sheetContext).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text('LinkedIn profile *', style: Theme.of(sheetContext).textTheme.bodyMedium),
                        ),
                        if (profileLinkedin.isNotEmpty)
                          Text('from your profile', style: Theme.of(sheetContext).textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: linkedinController,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(hintText: 'https://linkedin.com/in/...'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Motivation letter * (minimum $kMinMotivationChars characters)',
                      style: Theme.of(sheetContext).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteController,
                      maxLines: 8,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Tell the startup about your relevant experience and why you\'re interested...',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$charCount / $kMinMotivationChars characters minimum',
                      style: TextStyle(
                        fontSize: 12,
                        color: charCount >= kMinMotivationChars ? AppColors.secondary : AppColors.textMuted,
                      ),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 8),
                      Text(error!, style: const TextStyle(color: AppColors.rejected)),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                setModalState(() => isSubmitting = true);
                                final err = await ref.read(applicationControllerProvider).apply(
                                      oppId: opportunity.id,
                                      oppTitle: opportunity.title,
                                      startupId: opportunity.startupId,
                                      note: noteController.text,
                                      linkedinUrl: linkedinController.text,
                                    );
                                if (err == null) {
                                  if (linkedinController.text.trim() != profileLinkedin) {
                                    ref.read(authControllerProvider).updateProfile(
                                          name: appUser?.name ?? '',
                                          about: appUser?.about ?? '',
                                          skills: appUser?.skills ?? [],
                                          linkedinUrl: linkedinController.text,
                                          photoUrl: appUser?.photoUrl ?? '',
                                        );
                                  }
                                  Navigator.of(sheetContext).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Application submitted!')),
                                  );
                                } else {
                                  setModalState(() {
                                    isSubmitting = false;
                                    error = err;
                                  });
                                }
                              },
                        child: isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Submit Application'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarkIds = ref.watch(myBookmarkIdsProvider).value ?? {};
    final isBookmarked = bookmarkIds.contains(opportunity.id);
    final hasApplied = ref.watch(hasAppliedProvider(opportunity.id)).value ?? false;
    final isPaid = opportunity.compensationType == 'Paid';

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: isBookmarked ? AppColors.primary : null,
            ),
            onPressed: () => ref.read(bookmarkControllerProvider).toggleBookmark(opportunity.id),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(opportunity.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyDetailScreen(startupId: opportunity.startupId),
                  ),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    opportunity.startupName,
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, size: 16, color: AppColors.secondary),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: opportunity.skillsNeeded.map((skill) {
                return Chip(label: Text(skill), backgroundColor: AppColors.surfaceElevated);
              }).toList(),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(opportunity.location, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.work_outline, size: 16, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(opportunity.type, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.monetization_on_outlined,
                        size: 16, color: isPaid ? AppColors.accepted : AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      opportunity.compensationDetails.isNotEmpty
                          ? '${opportunity.compensationType} · ${opportunity.compensationDetails}'
                          : opportunity.compensationType,
                      style: TextStyle(
                        color: isPaid ? AppColors.accepted : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(opportunity.description, style: Theme.of(context).textTheme.bodyLarge),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: hasApplied
                  ? ElevatedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Applied'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.surfaceElevated,
                        disabledBackgroundColor: AppColors.surfaceElevated,
                        foregroundColor: AppColors.textSecondary,
                      ),
                    )
                  : ElevatedButton(
                      onPressed: () => _showApplyModal(context, ref),
                      child: const Text('Apply Now'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
