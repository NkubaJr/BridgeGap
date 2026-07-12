import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/opportunity_provider.dart';
import '../../providers/startup_provider.dart';
import '../../theme/app_colors.dart';
import '../../models/opportunity.dart';

const List<String> kOpportunityTypes = ['Internship', 'Volunteer', 'Part-time'];
const List<String> kCompensationTypes = ['Paid', 'Unpaid'];

class CreateOpportunityScreen extends ConsumerStatefulWidget {
  final Opportunity? existing;
  const CreateOpportunityScreen({super.key, this.existing});

  @override
  ConsumerState<CreateOpportunityScreen> createState() => _CreateOpportunityScreenState();
}

class _CreateOpportunityScreenState extends ConsumerState<CreateOpportunityScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _locationController;
  late final TextEditingController _compensationDetailsController;
  final _skillInputController = TextEditingController();
  List<String> _skills = [];
  String _selectedType = kOpportunityTypes.first;
  String _selectedCompensationType = kCompensationTypes.last;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _descController = TextEditingController(text: widget.existing?.description ?? '');
    _locationController = TextEditingController(text: widget.existing?.location ?? '');
    _compensationDetailsController =
        TextEditingController(text: widget.existing?.compensationDetails ?? '');
    if (widget.existing != null) {
      _skills = List.from(widget.existing!.skillsNeeded);
      _selectedType = widget.existing!.type;
      _selectedCompensationType = widget.existing!.compensationType;
    }
  }

  void _addSkill() {
    final value = _skillInputController.text.trim();
    if (value.isNotEmpty && !_skills.contains(value)) {
      setState(() {
        _skills.add(value);
        _skillInputController.clear();
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (_titleController.text.trim().isEmpty ||
        _descController.text.trim().isEmpty ||
        _skills.isEmpty ||
        _locationController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields and add at least one skill.');
      return;
    }

    final myStartup = ref.read(myStartupProvider).value;
    if (myStartup == null) {
      setState(() => _errorMessage = 'Startup profile not found.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final error = await ref.read(opportunityControllerProvider).postOpportunity(
          existingId: widget.existing?.id,
          startupId: myStartup.id,
          startupName: myStartup.name,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          skillsNeeded: _skills,
          type: _selectedType,
          location: _locationController.text.trim(),
          compensationType: _selectedCompensationType,
          compensationDetails: _compensationDetailsController.text.trim(),
        );

    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Opportunity' : 'New Opportunity')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Find your next star contributor.', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            Text('Opportunity title', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'e.g. Frontend React Engineer'),
            ),
            const SizedBox(height: 16),
            Text('Description', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Describe the mission, the impact, and the day-to-day.',
              ),
            ),
            const SizedBox(height: 16),
            Text('Skills needed', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _skillInputController,
                    decoration: const InputDecoration(hintText: 'Add a skill and press +'),
                    onSubmitted: (_) => _addSkill(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _addSkill,
                  icon: const Icon(Icons.add_circle, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills.map((skill) {
                return Chip(
                  label: Text(skill),
                  backgroundColor: AppColors.surfaceElevated,
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => setState(() => _skills.remove(skill)),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Type', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedType,
                        dropdownColor: AppColors.surface,
                        items: kOpportunityTypes
                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (val) => setState(() => _selectedType = val ?? _selectedType),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Location', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _locationController,
                        decoration: const InputDecoration(hintText: 'Remote / SF'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Compensation', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedCompensationType,
                    dropdownColor: AppColors.surface,
                    items: kCompensationTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedCompensationType = val ?? _selectedCompensationType),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _compensationDetailsController,
                    decoration: const InputDecoration(hintText: 'e.g. \$150/month (optional)'),
                  ),
                ),
              ],
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(_errorMessage!, style: const TextStyle(color: AppColors.rejected)),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSubmit,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(isEditing ? 'Save Changes' : 'Post Opportunity'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
