import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../service/setting_service.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeState();
}

class _WelcomeState extends State<WelcomeScreen> {
  int _currentStep = 1;
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  bool _firstNameSubmitted = false;
  bool _lastNameSubmitted = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  String _buildInitials() {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final firstInitial = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final lastInitial = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$firstInitial$lastInitial';
  }

  String _buildGreeting() {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final fullName = '$firstName $lastName'.trim();
    if (fullName.isEmpty) return 'Hi, there';
    return 'Hi, $fullName';
  }

  Widget _buildNameStepContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'First Name *',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _firstNameController,
          textInputAction: TextInputAction.next,
          maxLength: 20,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Enter your first name',
            errorText:
                _firstNameSubmitted && _firstNameController.text.trim().isEmpty
                ? 'First name is required'
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE4E6EE)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE4E6EE)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Last Name *',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _lastNameController,
          textInputAction: TextInputAction.done,
          maxLength: 20,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Enter your last name',
            errorText:
                _lastNameSubmitted && _lastNameController.text.trim().isEmpty
                ? 'Last name is required'
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE4E6EE)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE4E6EE)),
            ),
          ),
        ),
        const SizedBox(height: 40),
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE4E6EE)),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
            Text(
              "LOMHO",
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14181F),
              ),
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
                    onNext: () async {
                      setState(() {
                        _firstNameSubmitted = true;
                        _lastNameSubmitted = true;
                      });
                      final first = _firstNameController.text.trim();
                      final last = _lastNameController.text.trim();
                      if (first.isEmpty || last.isEmpty) return;
                      await SettingsService().saveName(first, last);
                      if (!context.mounted) return;
                      context.go('/home');
                    },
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
