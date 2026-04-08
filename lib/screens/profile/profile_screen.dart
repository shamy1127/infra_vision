import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/user_model.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/theme.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    // One-time initialization from the current user state
    final user = ref.read(currentUserProvider);
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final currentUser = ref.read(currentUserProvider);
    if (currentUser != null) {
      final updatedUser = currentUser.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        updatedAt: DateTime.now(),
      );

      // Trigger the update via our centralized AuthNotifier
      await ref.read(authNotifierProvider.notifier).updateProfile(updatedUser);

      if (!mounted) return;

      final error = ref.read(authNotifierProvider).error;
      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile updated successfully'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Update failed: $error'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    // Use the provider's native loading state
    final isLoading = ref.watch(authNotifierProvider).isLoading;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildAvatarPicker(colorScheme),
              const SizedBox(height: AppSpacing.xl),

              TextFormField(
                controller: _nameController,
                enabled: !isLoading,
                decoration: _inputDecoration(
                    'Full Name', Icons.person_outline, colorScheme),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter your name'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                enabled: !isLoading,
                decoration: _inputDecoration(
                    'Email Address', Icons.email_outlined, colorScheme),
                validator: (value) {
                  if (value == null || !value.contains('@'))
                    return 'Please enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                enabled: !isLoading,
                decoration: _inputDecoration(
                    'Phone Number', Icons.phone_outlined, colorScheme),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter your phone number'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),

              // Read-only Role Badge
              _buildRoleInfo(currentUser, colorScheme, textTheme),

              const SizedBox(height: AppSpacing.xl),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md)),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text('Save Changes',
                          style: textTheme.titleMedium?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarPicker(ColorScheme colorScheme) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: colorScheme.primary.withOpacity(0.1),
          child: Icon(Icons.person, size: 50, color: colorScheme.primary),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: () {}, // Logic for Firebase Storage image upload
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(color: colorScheme.surface, width: 2),
              ),
              child: Icon(Icons.camera_alt,
                  size: 18, color: colorScheme.onPrimary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleInfo(
      UserModel? user, ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined,
              color: colorScheme.primary, size: 20),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Assigned Role',
                  style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.5))),
              Text(user?.role.displayName ?? 'Standard User',
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const Spacer(),
          Icon(Icons.lock_outline,
              size: 16, color: colorScheme.onSurface.withOpacity(0.3)),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
      String label, IconData icon, ColorScheme colorScheme) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: colorScheme.primary, size: 20),
      border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.2),
    );
  }
}
