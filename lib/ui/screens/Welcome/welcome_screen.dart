import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../service/setting_service.dart';
import '../../widgets/logo_title.dart';
import '../../widgets/name_form.dart';
import 'widget/nav_panel.dart';

/// The first screen of the app: a picture, then the name of the user.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeState();
}

class _WelcomeState extends State<WelcomeScreen> {
  int _currentStep = 1;
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  bool _submitted = false; // true after the user taps Continue

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  // The Continue button of the second step
  Future<void> _saveName() async {
    setState(() {
      _submitted = true;
    });
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();
    if (first.isEmpty || last.isEmpty) return;
    await SettingsService().saveName(first, last);
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LogoTitle()),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _currentStep == 1 ? _buildPictureStep() : _buildNameStep(),
        ),
      ),
    );
  }

  Widget _buildPictureStep() {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Image.asset('assets/welcome-screen-riel-usd.webp'),
          ),
        ),
        NavPanel(
          title: 'Dollars and Riels,\nin One Pocket.',
          description:
              'Every account holds both \$ and ៛. Pay in whichever you have, '
              'and Lomho adds it all up.',
          currentStep: 1,
          totalSteps: 2,
          stepLabel: 'Meet Lomho',
          onNext: () => setState(() => _currentStep = 2),
        ),
      ],
    );
  }

  Widget _buildNameStep() {
    return SingleChildScrollView(
      child: NavPanel(
        title: 'What should we call you?',
        description: 'Lomho greets you by your name.',
        currentStep: 2,
        totalSteps: 2,
        stepLabel: 'YOUR NAME',
        buttonText: 'Continue',
        onBack: () => setState(() => _currentStep = 1),
        bodyContent: Padding(
          padding: const EdgeInsets.only(top: 16),
          child: NameForm(
            firstNameController: _firstNameController,
            lastNameController: _lastNameController,
            showErrors: _submitted,
            onChanged: () => setState(() {}),
          ),
        ),
        onNext: _saveName,
        footerText: 'You can change it later in Settings.',
      ),
    );
  }
}
