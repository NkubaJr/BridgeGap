import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/startup_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/image_helpers.dart';
import '../../widgets/status_badge.dart';
import '../startup/startup_setup_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _photoValueController = TextEditingController();
  final _aboutController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _skillInputController = TextEditingController();
  List<String> _skills = [];
  bool _initialized = false;
  bool _isSaving = false;
  bool _isPickingImage = false;
  String? _errorMessage;

  Future<void> _pickImage() async {
    setState(() {
      _isPickingImage = true;
      _errorMessage = null;
    });
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 70,
      );
      if (file == null) {
        setState(() => _isPickingImage = false);
        return;
      }
      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > 700000) {
        setState(() {
          _isPickingImage = false;
          _errorMessage = 'That image is too large. Please choose a smaller photo.';
        });
        return;
      }
      final mimeType = file.mimeType ?? 'image/jpeg';
      final dataUri = 'data:$mimeType;base64,${base64Encode(bytes)}';
      setState(() {
        _photoValueController.text = dataUri;
        _isPickingImage = false;
      });
    } catch (e) {
      setState(() {
        _isPickingImage = false;
        _errorMessage = 'Could not load that image: $e';
      });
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

  Future<void> _handleSave(UserRole role) async {
    if (_nameController.text.trim().isEmpty ||
        _aboutController.text.trim().isEmpty ||
        _linkedinController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Name, About, and LinkedIn are required.');
      return;
    }
    if (role == UserRole.student && _skills.length < 5) {
      setState(() => _errorMessage = 'Please add at least 5 skills.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    await ref.read(authControllerProvider).updateProfile(
          name: _nameController.text,
          about: _aboutController.text,
          skills: _skills,
          linkedinUrl: _linkedinController.text,
          photoUrl: _photoValueController.text,
        );

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appUser = ref.watch(currentAppUserProvider).value;

    if (appUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_initialized) {
      _nameController.text = appUser.name;
      _photoValueController.text = appUser.photoUrl;
      _aboutController.text = appUser.about;
      _linkedinController.text = appUser.linkedinUrl;
      _skills = List.from(appUser.skills);
      _initialized = true;
    }

    final avatarImage = avatarImageProvider(_photoValueController.text);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.surfaceElevated,
              backgroundImage: avatarImage,
              child: avatarImage == null
                  ? Text(
                      appUser.name.isNotEmpty ? appUser.name[0].toUpperCase() : '?',
                      style: Theme.of(context).textTheme.headlineMedium,
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: _isPickingImage ? null : _pickImage,
                  icon: _isPickingImage
                      ? const SizedBox(
                          height: 14,
                          width: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload_outlined, size: 16),
                  label: Text(_isPickingImage ? 'Loading...' : 'Upload Photo'),
                ),
                if (_photoValueController.text.trim().isNotEmpty) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => setState(() => _photoValueController.text = ''),
                    child: const Text('Remove', style: TextStyle(color: AppColors.rejected)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(appUser.email, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            StatusBadge(status: userRoleToString(appUser.role)),
            const SizedBox(height: 28),

            if (appUser.role == UserRole.startup)
              Consumer(
                builder: (context, ref, _) {
                  final myStartup = ref.watch(myStartupProvider).value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: ListTile(
                      tileColor: AppColors.surface,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      leading: const Icon(Icons.storefront_outlined),
                      title: const Text('Edit Startup Profile'),
                      trailing: myStartup != null
                          ? StatusBadge(status: myStartup.verified ? 'verified' : 'unverified')
                          : null,
                      onTap: myStartup == null
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StartupSetupScreen(existing: myStartup),
                                ),
                              );
                            },
                    ),
                  );
                },
              ),

            Align(
              alignment: Alignment.centerLeft,
              child: Text('Full name *', style: Theme.of(context).textTheme.bodyMedium),
            ),
            const SizedBox(height: 8),
            TextField(controller: _nameController, decoration: const InputDecoration(hintText: 'Your full name')),
            const SizedBox(height: 20),

            Align(
              alignment: Alignment.centerLeft,
              child: Text('About *', style: Theme.of(context).textTheme.bodyMedium),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _aboutController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'A short bio — your background, interests, and what you\'re looking for.',
              ),
            ),
            const SizedBox(height: 20),

            Align(
              alignment: Alignment.centerLeft,
              child: Text('LinkedIn profile *', style: Theme.of(context).textTheme.bodyMedium),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _linkedinController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(hintText: 'https://linkedin.com/in/...'),
            ),
            const SizedBox(height: 20),

            if (appUser.role == UserRole.student) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Skills * (minimum 5)', style: Theme.of(context).textTheme.bodyMedium),
              ),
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
              if (_skills.length < 5) ...[
                const SizedBox(height: 6),
                Text(
                  'Add ${5 - _skills.length} more to meet the minimum.',
                  style: const TextStyle(color: AppColors.pending, fontSize: 12),
                ),
              ],
              const SizedBox(height: 20),
            ],

            if (_errorMessage != null) ...[
              Text(_errorMessage!, style: const TextStyle(color: AppColors.rejected)),
              const SizedBox(height: 12),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : () => _handleSave(appUser.role),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Save Profile'),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => ref.read(authControllerProvider).logout(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.rejected,
                  side: const BorderSide(color: AppColors.rejected),
                ),
                child: const Text('Logout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
