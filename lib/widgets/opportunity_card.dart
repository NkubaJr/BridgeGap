import 'package:flutter/material.dart';
import '../models/opportunity.dart';
import '../theme/app_colors.dart';

class OpportunityCard extends StatelessWidget {
  final Opportunity opportunity;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool hasApplied;

  const OpportunityCard({
    super.key,
    required this.opportunity,
    this.onTap,
    this.trailing,
    this.hasApplied = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPaid = opportunity.compensationType == 'Paid';
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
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
                  if (hasApplied)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.secondary.withOpacity(0.4)),
                      ),
                      child: const Text(
                        'Applied',
                        style: TextStyle(color: AppColors.secondary, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  if (trailing != null) trailing!,
                ],
              ),
              const SizedBox(height: 4),
              Text(
                opportunity.startupName,
                style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: opportunity.skillsNeeded.take(3).map((skill) {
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
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(opportunity.location, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(width: 12),
                  const Icon(Icons.work_outline, size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(opportunity.type, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (isPaid ? AppColors.accepted : AppColors.textMuted).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  opportunity.compensationDetails.isNotEmpty
                      ? '${opportunity.compensationType} · ${opportunity.compensationDetails}'
                      : opportunity.compensationType,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isPaid ? AppColors.accepted : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
