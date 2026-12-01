import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

import '../../../model/user_settings.dart';
import '../../widgets/main_navigation.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeState();
}

class _WelcomeState extends State<WelcomeScreen> {
  int _currentStep = 1;
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  /// Built from what is typed so far. The preview uses its greeting()
  /// (first name only) and initials() (first + last), same as Home.
  UserSettings get _typedSettings => UserSettings(
    firstName: _firstNameController.text.trim(),
    lastName: _lastNameController.text.trim(),
  );

  /// Both names are required before the user can continue.
  bool get _canContinue =>
      _firstNameController.text.trim().isNotEmpty &&
      _lastNameController.text.trim().isNotEmpty;

  void _finish() {
    final settings = _typedSettings..onboarded = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MainNavigation(settings: settings)),
    );
  }

  Widget _buildNameField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required TextInputAction action,
    ValueChanged<String>? onSubmitted,
  }) {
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
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            hintText: hint,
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

  Widget _buildNameStepContent() {
    final preview = _typedSettings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildNameField(
          label: 'First name',
          hint: 'e.g. Dom',
          controller: _firstNameController,
          action: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        _buildNameField(
          label: 'Last name',
          hint: 'e.g. Phal',
          controller: _lastNameController,
          action: TextInputAction.done,
          onSubmitted: (_) {
            if (_canContinue) _finish();
          },
        ),
        const SizedBox(height: 36),
        const Text(
          'PREVIEW',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: AppColors.textSecondary,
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
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  preview.initials(),
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome to Lomho',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    preview.greeting(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Same color as the welcome picture's own background, so the
      // picture blends into the page instead of looking like a box.
      backgroundColor: AppColors.welcomeBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/Lomho_Logo.webp',
                height: 32,
                width: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              "LOMHO",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _currentStep == 1
              ? Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Image.asset(
                          'assets/welcome-screen-riel-usd.webp',
                        ),
                      ),
                    ),
                    NavPanel(
                      title: 'Dollars and Riels,\nin One Pocket.',
                      description: 'Every account holds both \$ and ៛. Pay in whichever you have, and Lomho adds it all up.',
                      currentStep: 1,
                      totalSteps: 2,
                      stepLabel: 'Meet Lomho',
                      onNext: () {
                        setState(() {
                          _currentStep = 2;
                        });
                      },
                    ),
                  ],
                )
              : SingleChildScrollView(
                  child: NavPanel(
                    title: 'What should we call you?',
                    description: 'Lomho greets you by your name.',
                    currentStep: 2,
                    totalSteps: 2,
                    stepLabel: 'YOUR NAME',
                    buttonText: 'Continue',
                    onBack: () {
                      setState(() {
                        _currentStep = 1;
                      });
                    },
                    bodyContent: _buildNameStepContent(),
                    // null disables the button until both names are filled.
                    onNext: () {},
                    footerText: 'You can change it later in Settings.',
                  ),
                ),
        ),
      ),
    );
  }
}

class NavPanel extends StatelessWidget {
  final String title;
  final String description;
  final int currentStep;
  final int totalSteps;
  final String stepLabel;
  final String buttonText;
  final VoidCallback? onNext; // null = button disabled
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
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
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
                  color: isActive ? AppColors.mint : AppColors.border,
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
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        if (bodyContent != null) ...[const SizedBox(height: 20), bodyContent!],
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: onNext,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.navy,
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
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
