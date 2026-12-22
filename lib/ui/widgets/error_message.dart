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

/// The red text under a box that has a mistake.
class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key, this.left = 2});

  final String message;
  final double left; // the space before the text

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 4, left: left),
      child: Text(
        message,
        style: TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontSize: 12,
        ),
      ),
    );
  }
}
