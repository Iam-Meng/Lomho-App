import 'package:flutter/material.dart';

import '../../../service/setting_service.dart';
import '../../widgets/button_pair.dart';
import '../../widgets/name_form.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  bool _submitted = false; // true after the user taps Save

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  // Fills the two boxes with the current name.
  Future<void> _loadName() async {
    final first = await SettingsService().loadFirstName();
    final last = await SettingsService().loadLastName();
    if (!mounted) return;
    setState(() {
      _firstNameController.text = first;
      _lastNameController.text = last;
    });
  }

  Future<void> _save() async {
    setState(() {
      _submitted = true;
    });
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();
    if (first.isEmpty || last.isEmpty) return;

    await SettingsService().saveName(first, last);
    if (!mounted) return;
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              NameForm(
                firstNameController: _firstNameController,
                lastNameController: _lastNameController,
                showErrors: _submitted,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 24),
              ButtonPair(
                leftLabel: 'Discard',
                onLeft: () => Navigator.of(context).maybePop(),
                rightLabel: 'Save',
                onRight: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
