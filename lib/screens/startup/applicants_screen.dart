import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/opportunity.dart';
import '../../models/application.dart';
import '../../providers/application_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/image_helpers.dart';
import '../../widgets/status_badge.dart';

class ApplicantsScreen extends ConsumerWidget {
  final Opportunity opportunity;
  const ApplicantsScreen({super.key, required this.opportunity});

  Future<void> _openLink(BuildContext context, String link) async {
    var url = link.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link.')),
      );
    }
  }

  void _showManualEmailDialog(
    BuildContext context, {
    required String toEmail,
    required String subject,
    required String body,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Copy email details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'No mail app was detected. Copy the details below to send manually.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Text('To: $toEmail', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('Subject: $subject', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(body),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: 'To: $toEmail\nSubject: $subject\n\n$body'));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied to clipboard.')),
              );
            },
            child: const Text('Copy All'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAccept(BuildContext context, WidgetRef ref, Application app) async {
    await ref.read(applicationControllerProvider).updateStatus(app.id, 'accepted');
    if (!context.mounted) return;
    await _promptFollowUpEmail(context, app);
  }

  /// Percent-encodes a mailto component the way mail clients actually expect:
  /// spaces as %20, not '+'. Dart's Uri(queryParameters:) uses form-style
  /// encoding (spaces -> '+') which many mail apps display literally instead
  /// of decoding back to a space - that was the bug causing "+we+would+...".
  String _encodeMailtoComponent(String value) {
    return Uri.encodeComponent(value).replaceAll('+', '%2B');
  }

  Future<void> _promptFollowUpEmail(BuildContext context, Application app) async {
    final sendEmail = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Send a follow-up email?'),
        content: Text(
          '${app.studentName} has been accepted. Would you like to reach out with next steps?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not now'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Send Email'),
          ),
        ],
      ),
    );

    if (sendEmail == true && app.studentEmail.isNotEmpty) {
      final subject = 'You\'ve been accepted: ${opportunity.title}';
      final body =
          'Hi ${app.studentName},\n\n'
          'Congratulations! We would like to move forward with your application for "${opportunity.title}".\n\n'
          'Next steps:\n\n\n'
          'Best,\n${opportunity.startupName}';

      final mailtoString = 'mailto:${app.studentEmail}'
          '?subject=${_encodeMailtoComponent(subject)}'
          '&body=${_encodeMailtoComponent(body)}';
      final mailUri = Uri.parse(mailtoString);

      bool launched = false;
      try {
        launched = await launchUrl(mailUri);
      } catch (_) {
        launched = false;
      }

      if (!launched && context.mounted) {
        _showManualEmailDialog(context, toEmail: app.studentEmail, subject: subject, body: body);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicantsAsync = ref.watch(applicantsForOpportunityProvider(opportunity.id));

    return Scaffold(
      appBar: AppBar(title: Text(opportunity.title)),
      body: applicantsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (applicants) {
          if (applicants.isEmpty) {
            return const Center(child: Text('No applicants yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: applicants.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final app = applicants[index];
              final avatarImage = avatarImageProvider(app.studentPhotoUrl);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.surfaceElevated,
                            backgroundImage: avatarImage,
                            child: avatarImage == null
                                ? Text(app.studentName.isNotEmpty ? app.studentName[0].toUpperCase() : '?')
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(app.studentName, style: Theme.of(context).textTheme.titleMedium),
                                if (app.studentEmail.isNotEmpty)
                                  Text(app.studentEmail, style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          StatusBadge(status: app.status),
                        ],
                      ),
                      if (app.about.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text('About', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(app.about, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                      if (app.skills.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text('Skills', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: app.skills.map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(skill, style: Theme.of(context).textTheme.bodySmall),
                            );
                          }).toList(),
                        ),
                      ],
                      if (app.linkedinUrl.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => _openLink(context, app.linkedinUrl),
                          child: const Row(
                            children: [
                              Icon(Icons.link, size: 16, color: AppColors.primary),
                              SizedBox(width: 4),
                              Text(
                                'View LinkedIn Profile',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (app.note.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text('Motivation letter', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(app.note, style: Theme.of(context).textTheme.bodyMedium),
                        ),
                      ],
                      const SizedBox(height: 14),
                      if (app.status == 'pending')
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _handleAccept(context, ref, app),
                                child: const Text('Accept'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => ref
                                    .read(applicationControllerProvider)
                                    .updateStatus(app.id, 'rejected'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.rejected,
                                  side: const BorderSide(color: AppColors.rejected),
                                ),
                                child: const Text('Reject'),
                              ),
                            ),
                          ],
                        ),
                      if (app.status == 'accepted' && app.studentEmail.isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _promptFollowUpEmail(context, app),
                            icon: const Icon(Icons.email_outlined, size: 16),
                            label: const Text('Send Follow-up Email'),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
