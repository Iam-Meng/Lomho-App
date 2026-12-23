import 'package:flutter/material.dart';

/// One step of the Welcome screen: the step bars, the text and the button.
class NavPanel extends StatelessWidget {
  final String title;
  final String description;
  final int currentStep;
  final int totalSteps;
  final String stepLabel;
  final String buttonText;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final Widget? bodyContent;
  final String? footerText;

  const NavPanel({
    super.key,
    required this.title,
    required this.description,
    required this.currentStep,
    required this.totalSteps,
    required this.stepLabel,
    this.buttonText = 'Next',
    required this.onNext,
    this.onBack,
    this.bodyContent,
    this.footerText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onBack != null) ...[
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE4E6EE)),
              ),
              child: const Icon(Icons.chevron_left, size: 22),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          children: [
            ...List.generate(totalSteps, (index) {
              final isActive = index <= currentStep - 1;
              return Container(
                margin: const EdgeInsets.only(right: 6),
                width: isActive ? 22 : 18,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF4C5FD5)
                      : const Color(0xFFE4E6EE),
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
            const SizedBox(width: 8),
            Text(
              'Step $currentStep of $totalSteps · $stepLabel',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          description,
          style: const TextStyle(fontSize: 15, color: Colors.grey, height: 1.4),
        ),
        if (bodyContent != null) ...[const SizedBox(height: 20), bodyContent!],
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: onNext,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF14181F),
              shape: const StadiumBorder(),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(buttonText),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ),
        if (footerText != null) ...[
          const SizedBox(height: 12),
          Center(
            child: Text(
              footerText!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ],
    );
  }
}
