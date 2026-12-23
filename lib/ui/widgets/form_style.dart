import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The shared look of form fields.
InputDecoration boxDecoration(String hint) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: AppColors.border),
  );

  return InputDecoration(
    hintText: hint,
    errorMaxLines: 2,
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: border,
    enabledBorder: border,
  );
}

/// The small title above a box.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// A form that scrolls. Used by the screens that create or edit something.
class ScrollForm extends StatelessWidget {
  const ScrollForm({
    super.key,
    required this.formKey,
    required this.hasError,
    required this.children,
  });

  final GlobalKey<FormState> formKey;
  final bool hasError; // true after the user saved with a mistake
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: formKey,
        // After a mistake, errors go away while the user fixes them
        autovalidateMode: hasError
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}
