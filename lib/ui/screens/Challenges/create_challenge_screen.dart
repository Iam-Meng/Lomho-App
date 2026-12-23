import 'package:flutter/material.dart';

import '../../../model/account.dart';
import '../../../model/category.dart';
import '../../../model/challenge.dart';
import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../../service/setting_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/currency_selector.dart';
import '../../widgets/date_time_buttons.dart';
import '../../widgets/dropdown_box.dart';
import '../../widgets/error_message.dart';
import '../../widgets/form_style.dart';
import '../../widgets/money_field.dart';

/// The form for a new challenge. It has two types:
/// Saving Budget is a limit for one category until the end date.
/// Saving Goal is an amount to reach in a Saving account.
class CreateChallengeScreen extends StatefulWidget {
  const CreateChallengeScreen({super.key});

  @override
  State<CreateChallengeScreen> createState() => _CreateChallengeScreenState();
}

class _CreateChallengeScreenState extends State<CreateChallengeScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _hasError = false; // true when Create found a mistake
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _limitController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  bool _isGoal = false; // false is Saving Budget, true is Saving Goal
  Category? _category;
  String? _accountId;
  Currency _currency = Currency.usd;
  DateTime _end = endOfMonth(DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadCurrency();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // Starts with the default currency chosen in Settings.
  Future<void> _loadCurrency() async {
    final currency = await SettingsService().loadCurrency();
    if (!mounted) return;
    setState(() {
      _currency = currency;
    });
  }

  void _changeType(bool isGoal) {
    if (isGoal == _isGoal) return;
    final String name = _nameController.text;
    final String note = _noteController.text;
    _formKey.currentState!.reset(); // hides the errors, but empties every box
    _nameController.text = name;
    _noteController.text = note;
    setState(() {
      _isGoal = isGoal;
      _hasError = false;
      _category = null;
      _accountId = null;
      _limitController.clear();
    });
  }

  void _changeCurrency(Currency currency) {
    setState(() {
      // $ has decimals and ៛ has commas, so the user types the amount again
      if (currency != _currency) _limitController.clear();
      _currency = currency;
    });
  }

  String? _validateName(String? value) {
    if (value!.trim().isEmpty) return 'Name is required';
    return null;
  }

  String? _validateCategory(Category? category) {
    if (category == null) return 'Choose a category';
    if (challengeService.hasChallenge(category, DateTime.now())) {
      return 'This category already has a challenge';
    }
    return null;
  }

  String? _validateAccount(String? accountId) {
    if (_savingAccounts().isEmpty) return 'Create a Saving account first';
    if (accountId == null) return 'Choose an account';
    if (goalService.hasGoal(accountId)) {
      return 'This account already has a goal';
    }
    return null;
  }

  // The id and the name of every Saving account
  Map<String, String> _savingAccounts() {
    final Map<String, String> names = {};
    for (final account in accountService.getAll()) {
      if (account.type == AccountType.saving) names[account.id] = account.name;
    }
    return names;
  }

  String? _validateLimit(String? value) {
    if (value!.isEmpty) return 'Amount is required';
    final int? limit = _currency.parse(value);
    if (limit == null) return 'Enter a number';
    if (limit <= 0) return 'Amount must be more than 0';
    if (_isGoal) return _validateTarget(limit);
    if (_category == null) return null;

    // The challenge would fail immediately
    final DateTime now = DateTime.now();
    final int spent = challengeService.getSpent(
      _category!,
      DateTime(now.year, now.month, now.day), // 00:00 today
      now,
      _currency,
    );
    if (spent > limit) {
      return 'You already spent ${_currency.format(spent)} today';
    }
    return null;
  }

  // The goal would be completed immediately
  String? _validateTarget(int target) {
    if (_accountId == null) return null;
    final int saved = goalService.getSaved(_accountId!, _currency);
    if (saved >= target) return 'You already have ${_currency.format(saved)}';
    return null;
  }

  void _create() {
    final DateTime now = DateTime.now();
    // validate shows the errors, so it must always run
    final bool isValid = _formKey.currentState!.validate() && _end.isAfter(now);
    setState(() {
      _hasError = !isValid;
    });
    if (!isValid) return;

    if (_isGoal) {
      goalService.createGoal(
        name: _nameController.text,
        accountId: _accountId!,
        currency: _currency,
        target: _currency.parse(_limitController.text)!,
        now: now,
        end: _end,
        note: _noteController.text,
      );
      Navigator.of(context).pop();
      return;
    }

    challengeService.createChallenge(
      name: _nameController.text,
      category: _category!,
      currency: _currency,
      limit: _currency.parse(_limitController.text)!,
      now: now,
      end: _end,
      note: _noteController.text,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Create Challenge',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            // After a mistake, errors go away while the user fixes them
            autovalidateMode: _hasError
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Choose challenge type'),
                Row(
                  children: [
                    _buildTypeCard(
                      isGoal: false,
                      icon: Icons.receipt_long_outlined,
                      title: 'Saving Budget',
                      details: 'Spending limit',
                    ),
                    const SizedBox(width: 12),
                    _buildTypeCard(
                      isGoal: true,
                      icon: Icons.savings_outlined,
                      title: 'Saving Goal',
                      details: 'Target to save',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const FieldLabel('Name *'),
                TextFormField(
                  controller: _nameController,
                  maxLength: 20,
                  decoration: boxDecoration(
                    _isGoal ? 'e.g. New laptop' : 'e.g. Eat at home',
                  ).copyWith(counterText: ''), // no 0/20, so all spaces match
                  validator: _validateName,
                ),
                const SizedBox(height: 16),
                if (_isGoal) ..._buildAccount() else ..._buildCategory(),
                const SizedBox(height: 16),
                FieldLabel(_isGoal ? 'Target *' : 'Limit *'),
                Row(
                  // The buttons stay on the line of the amount text,
                  // also when an error shows below the box
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: MoneyField(
                        controller: _limitController,
                        currency: _currency,
                        validator: _validateLimit,
                      ),
                    ),
                    const SizedBox(width: 12),
                    CurrencySelector(
                      selected: _currency,
                      onChanged: _changeCurrency,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const FieldLabel('End date and time *'),
                DateTimeButtons(
                  value: _end,
                  firstDate: DateTime(today.year, today.month, today.day),
                  lastDate: DateTime(today.year + 5, 12, 31),
                  onChanged: (end) {
                    setState(() {
                      _end = end;
                    });
                  },
                ),
                if (_hasError && !_end.isAfter(DateTime.now()))
                  const ErrorText('Choose a time after now', left: 16),
                const SizedBox(height: 16),
                const FieldLabel('Note'),
                TextFormField(
                  controller: _noteController,
                  minLines: 3, // the same size as in Add Record
                  maxLines: 3,
                  decoration: boxDecoration('Add note'),
                ),
                const SizedBox(height: 32),
                Center(
                  child: FilledButton(
                    onPressed: _create,
                    style: FilledButton.styleFrom(
                      // Half of the screen width, the same as in Account
                      fixedSize: Size(MediaQuery.sizeOf(context).width / 2, 52),
                    ),
                    child: const Text('Create'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCategory() {
    return [
      const FieldLabel('Select Category *'),
      DropdownBox<Category>(
        value: _category,
        options: {
          for (final category in categoryService.getAll())
            if (category.type == RecordType.expense) category: category.name,
        },
        icons: {
          for (final category in categoryService.getAll())
            category: category.icon,
        },
        onChanged: (category) {
          setState(() {
            _category = category;
          });
        },
        validator: _validateCategory,
      ),
    ];
  }

  List<Widget> _buildAccount() {
    return [
      const FieldLabel('Saving Account *'),
      DropdownBox<String>(
        value: _accountId,
        options: _savingAccounts(),
        onChanged: (accountId) {
          setState(() {
            _accountId = accountId;
          });
        },
        validator: _validateAccount,
      ),
    ];
  }

  // One of the two cards the user can choose. The chosen one is dark.
  Widget _buildTypeCard({
    required bool isGoal,
    required IconData icon,
    required String title,
    required String details,
  }) {
    final bool isSelected = _isGoal == isGoal;

    return Expanded(
      child: OutlinedButton(
        onPressed: () => _changeType(isGoal),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
          foregroundColor: isSelected ? Colors.white : AppColors.textPrimary,
          backgroundColor: isSelected ? AppColors.navy : AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(details, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
