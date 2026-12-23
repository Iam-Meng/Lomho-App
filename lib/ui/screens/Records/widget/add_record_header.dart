import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

/// The top of Add Record: the close button, the title and the check button.
class AddRecordHeader extends StatelessWidget {
  const AddRecordHeader({super.key, required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close),
          ),
          const Expanded(
            child: Text(
              'Add Record',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Save',
            onPressed: onSave,
            icon: const Icon(Icons.check),
            color: AppColors.navy,
          ),
        ],
      ),
    );
  }
}
