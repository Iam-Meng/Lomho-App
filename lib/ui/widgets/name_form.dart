import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The two name boxes and the preview.
/// Used by the Welcome screen and the Edit Profile screen.
class NameForm extends StatelessWidget {
  const NameForm({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.showErrors,
    required this.onChanged,
  });

  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final bool showErrors; // true after the user taps Continue or Save
  final VoidCallback onChanged; // tells the screen to update the preview

  String _buildInitials() {
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final firstInitial = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final lastInitial = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$firstInitial$lastInitial';
  }

  String _buildGreeting() {
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final fullName = '$firstName $lastName'.trim();
    if (fullName.isEmpty) return 'Hi, there';
    return 'Hi, $fullName';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildNameField(
          label: 'First Name *',
          hint: 'Enter your first name',
          error: 'First name is required',
          controller: firstNameController,
          action: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        _buildNameField(
          label: 'Last Name *',
          hint: 'Enter your last name',
          error: 'Last name is required',
          controller: lastNameController,
          action: TextInputAction.done,
        ),
        const SizedBox(height: 40),
        _buildPreview(),
      ],
    );
  }

  Widget _buildNameField({
    required String label,
    required String hint,
    required String error,
    required TextEditingController controller,
    required TextInputAction action, // the button on the phone keyboard
  }) {
    final bool isEmpty = controller.text.trim().isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          textInputAction: action,
          maxLength: 20,
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            hintText: hint,
            errorText: showErrors && isEmpty ? error : null,
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PREVIEW',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF4C5FD5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _buildInitials(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome to Lomho',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      _buildGreeting(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
