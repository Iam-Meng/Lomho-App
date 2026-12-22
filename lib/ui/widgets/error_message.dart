import 'package:flutter/material.dart';

/// Shows a red message at the bottom of the screen.
/// Used when the error does not belong to one box.
void showErrorMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Theme.of(context).colorScheme.error,
    ),
  );
}
