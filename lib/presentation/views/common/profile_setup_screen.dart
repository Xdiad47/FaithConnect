import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/enums.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../services/firestore_service.dart';
import '../../viewmodels/notification_viewmodel.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../worshiper/main_navigation_screen.dart'; // ✅ CHANGED
import '../leader/leader_dashboard_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final String userId;
  final UserRole role;

  const ProfileSetupScreen({
    super.key,
    required this.userId,
    required this.role,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  final UserRepository _userRepository = UserRepository();
  final FirestoreService _firestoreService = FirestoreService();

  Faith? _selectedFaith;
  File? _profileImage;
  bool _isLoading = false;

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await _userRepository.pickProfilePhoto();
    if (image != null) {
      setState(() {
        _profileImage = image;
      });
    }
  }

  Future<void> _completeSetup() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.role == UserRole.worshiper && _selectedFaith == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your faith'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Prepare updates map
      Map<String, dynamic> updates = {};

      // Add bio if provided
      if (_bioController.text.trim().isNotEmpty) {
        updates['bio'] = _bioController.text.trim();
      }

      // Add faith if selected
      if (_selectedFaith != null) {
        updates['faith'] = _selectedFaith!.toString().split('.').last;
      }

      // Update profile with bio, faith, and photo
      await _userRepository.updateProfile(
        userId: widget.userId,
        bio: _bioController.text.trim().isNotEmpty
            ? _bioController.text.trim()
            : null,
        photoFile: _profileImage,
      );

      // Update faith separately if selected and not already in profile update
      if (_selectedFaith != null) {
        await _firestoreService.updateUser(
          widget.userId,
          {'faith': _selectedFaith!.toString().split('.').last},
        );
      }

      if (mounted) {
        // ✅ NEW: Start listening to notifications before navigation
        final notificationViewModel = context.read<NotificationViewModel>();
        notificationViewModel.listenToNotifications(widget.userId);

        // Navigate to home based on role
        if (widget.role == UserRole.worshiper) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainNavigationScreen()), // ✅ CHANGED
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LeaderDashboardScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Profile Photo
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.cardBackground,
                      image: _profileImage != null
                          ? DecorationImage(
                        image: FileImage(_profileImage!),
                        fit: BoxFit.cover,
                      )
                          : null,
                    ),
                    child: _profileImage == null
                        ? const Icon(
                      Icons.add_a_photo,
                      size: 40,
                      color: AppColors.textSecondary,
                    )
                        : null,
                  ),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: _pickImage,
                  child: const Text('Add Profile Photo'),
                ),

                const SizedBox(height: 32),

                // Faith Selection (Worshiper only)
                if (widget.role == UserRole.worshiper) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Select Your Faith *',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: Faith.values.map((faith) {
                      final isSelected = _selectedFaith == faith;
                      return ChoiceChip(
                        label: Text(faith.displayName),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedFaith = selected ? faith : null;
                          });
                        },
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? AppColors.white : AppColors.textPrimary,
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),
                ],

                // Bio Field
                CustomTextField(
                  controller: _bioController,
                  hintText: widget.role == UserRole.leader
                      ? 'Tell people about your ministry...'
                      : 'Tell us about yourself... (optional)',
                  maxLines: 4,
                  validator: (value) => Validators.validateBio(value),
                ),

                const SizedBox(height: 32),

                // Complete Setup Button
                CustomButton(
                  text: 'Complete Setup',
                  onPressed: _completeSetup,
                  isLoading: _isLoading,
                ),

                const SizedBox(height: 16),

                // Skip Button
                TextButton(
                  onPressed: () {
                    // ✅ NEW: Start listening to notifications before navigation
                    final notificationViewModel = context.read<NotificationViewModel>();
                    notificationViewModel.listenToNotifications(widget.userId);

                    // Navigate without completing profile
                    if (widget.role == UserRole.worshiper) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const MainNavigationScreen()), // ✅ CHANGED
                      );
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LeaderDashboardScreen(),
                        ),
                      );
                    }
                  },
                  child: const Text('Skip for now'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
