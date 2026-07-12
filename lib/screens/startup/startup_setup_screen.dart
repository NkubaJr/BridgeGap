import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/startup.dart';
import '../../providers/startup_provider.dart';
import '../../theme/app_colors.dart';

const List<String> kIndustries = [
  'Technology',
  'Design',
  'Marketing',
  'Finance',
  'Education',
  'Health',
  'Agriculture',
  'Other',
];

class StartupSetupScreen extends ConsumerStatefulWidget {
  final Startup? existing;
  const StartupSetupScreen({super.key, this.existing});

  @override
  ConsumerState<StartupSetupScreen> createState() => _StartupSetupScreenState();
}

class _StartupSetupScreenState extends ConsumerState<StartupSetupScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  String _selectedIndustry = kIndustries.first;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descController = TextEditingController(text: widget.existing?.description ?? '');
    if (widget.existing != null) {
      _selectedIndustry = widget.existing!.industry;
    }
  }

  Future<void> _handleSave() async {
    if (_nameController.text.trim().isEmpty || _descController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final error = await ref.read(startupControllerProvider).createOrUpdateStartup(
          existingId: widget.existing?.id,
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          industry: _selectedIndustry,
        );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Startup Profile' : 'Startup Setup')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isEditing && !widget.existing!.verified) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.pending.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.pending.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.pending, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Verification Pending — our team is reviewing your startup. You can still edit your post opportunities in the meantime.",
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            Text('Startup Profile', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            Text('Startup name', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'e.g. Quantum Flow'),
            ),
            const SizedBox(height: 16),
            Text('Industry', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedIndustry,
              dropdownColor: AppColors.surface,
              decoration: const InputDecoration(),
              items: kIndustries
                  .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedIndustry = val ?? _selectedIndustry),
            ),
            const SizedBox(height: 16),
            Text('Description', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Tell the community about your mission and the tech stack you\'re leveraging.',
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(_errorMessage!, style: const TextStyle(color: AppColors.rejected)),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSave,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(isEditing ? 'Save Changes' : 'Post Opportunity Setup'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
