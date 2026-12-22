import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Asks the user before something is deleted.
/// Gives back true only when the user taps Confirm.
Future<bool> showConfirmDialog(BuildContext context, String message) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirmation'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Back'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.expense),
          child: const Text('Confirm'),
        ),
      ],
    ),
  );
  // confirmed is null when the user taps outside the pop-up
  return confirmed == true;
}
