import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

/// The box of Add Record where the user types a note.
class NoteBox extends StatelessWidget {
  const NoteBox({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return TextField(
      controller: controller,
      minLines: 3,
      maxLines: 3,
      maxLength: 100,
      decoration: InputDecoration(
        hintText: 'Add note',
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.all(14),
        border: border,
        enabledBorder: border,
      ),
    );
  }
}
