import 'package:flutter/material.dart';

import '../../../model/account.dart';
import '../../../model/category.dart';
import '../../../model/challenge.dart';
import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../../service/setting_service.dart';
import '../../widgets/button_pair.dart';
import '../../widgets/date_time_buttons.dart';
import '../../widgets/dropdown_box.dart';
import '../../widgets/error_message.dart';
import '../../widgets/form_style.dart';
import '../../widgets/money_field.dart';
import '../../widgets/title_bar.dart';
import 'widget/type_cards.dart';

/// Used for both Create Challenge and Edit Challenge. It has two types:
/// Saving Budget is a limit for one category, from the start to the end.
/// Saving Goal is an amount to reach in a Saving account.
class ChallengeFormScreen extends StatefulWidget {
  const ChallengeFormScreen({super.key, this.challengeId, this.goalId});

  // Both are null when we create a new challenge
  final String? challengeId; // the Saving Budget to edit
  final String? goalId; // the Saving Goal to edit

  @override
  State<ChallengeFormScreen> createState() => _ChallengeFormScreenState();
}

class _ChallengeFormScreenState extends State<ChallengeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _hasError = false; // true when Save found a mistake
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _limitController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  bool _isGoal = false; // false is Saving Budget, true is Saving Goal
  Category? _category;
  String? _accountId;
  Currency _currency = Currency.usd;
  DateTime _start = DateUtils.dateOnly(DateTime.now()); // 00:00 today
  DateTime _end = endOfMonth(DateTime.now());

  bool get _isEditing => widget.challengeId != null || widget.goalId != null;

  @override
  void initState() {
    super.initState();
    if (widget.challengeId != null) {
      _fillChallenge();
    } else if (widget.goalId != null) {
      _fillGoal();
    } else {
      _loadCurrency();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // Edit: starts with the current values.
  void _fillChallenge() {
    final challenge = challengeService.getAll().firstWhere(
      (challenge) => challenge.id == widget.challengeId,
    );
    _nameController.text = challenge.name;
    _limitController.text = challenge.currency.formatNumber(challenge.limit);
    _noteController.text = challenge.note;
    _category = challenge.category;
    _currency = challenge.currency;
    _start = challenge.start;
    _end = challenge.end;
  }

  void _fillGoal() {
    final goal = goalService.getAll().firstWhere(
      (goal) => goal.id == widget.goalId,
    );
    _isGoal = true;
    _nameController.text = goal.name;
    _limitController.text = goal.currency.formatNumber(goal.target);
    _noteController.text = goal.note;
    _accountId = goal.accountId;
    _currency = goal.currency;
    _start = goal.start;
    _end = goal.end;
  }

  // Create: starts with the default currency chosen in Settings.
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
    if (challengeService.hasChallenge(
      category,
      _start,
      _end,
      DateTime.now(),
      exceptId: widget.challengeId,
    )) {
      return 'This category already has a challenge';
    }
    return null;
  }

  String? _validateAccount(String? accountId) {
    if (_savingAccounts().isEmpty) return 'Create a Saving account first';
    if (accountId == null) return 'Choose an account';
    if (goalService.hasGoal(accountId, exceptId: widget.goalId)) {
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
    final String? error = amountError(value!, _currency);
    if (error != null) return error;
    final int limit = _currency.parse(value)!;
    if (_isGoal) return _validateTarget(limit);
    if (_category == null) return null;

    // The challenge would fail immediately
    final int spent = challengeService.getSpent(
      _category!,
      _start,
      _end,
      _currency,
    );
    if (spent > limit) return 'You already spent ${_currency.format(spent)}';
    return null;
  }

  // The goal would be completed immediately
  String? _validateTarget(int target) {
    if (_accountId == null) return null;
    final int saved = goalService.getSaved(_accountId!, _currency);
    if (saved >= target) return 'You already have ${_currency.format(saved)}';
    return null;
  }

  String? _validateDates(DateTime now) {
    if (!_end.isAfter(now)) return 'Choose a time after now';
    if (!_end.isAfter(_start)) return 'End must be after start';
    return null;
  }

  void _save() {
    final DateTime now = DateTime.now();
    // validate shows the errors, so it must always run
    final bool isValid =
        _formKey.currentState!.validate() && _validateDates(now) == null;
    setState(() {
      _hasError = !isValid;
    });
    if (!isValid) return;

    final int amount = _currency.parse(_limitController.text)!;
    try {
      if (_isGoal) {
        goalService.saveGoal(
          id: widget.goalId,
          name: _nameController.text,
          accountId: _accountId!,
          currency: _currency,
          target: amount,
          now: now,
          start: _start,
          end: _end,
          note: _noteController.text,
        );
      } else {
        challengeService.saveChallenge(
          id: widget.challengeId,
          name: _nameController.text,
          category: _category!,
          currency: _currency,
          limit: amount,
          now: now,
          start: _start,
          end: _end,
          note: _noteController.text,
        );
      }
    } on StateError catch (error) {
      showErrorMessage(context, error.message); // it finished while editing
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final DateTime lastDate = DateTime(now.year + 5, 12, 31);
    final String? dateError = _hasError ? _validateDates(now) : null;

    return Scaffold(
      appBar: titleBar(_isEditing ? 'Edit Challenge' : 'Create Challenge'),
      body: SafeArea(
        child: ScrollForm(
          formKey: _formKey,
          hasError: _hasError,
          children: [
            if (!_isEditing) ...[
              const FieldLabel('Choose challenge type'),
              TypeCards(isGoal: _isGoal, onChanged: _changeType),
              const SizedBox(height: 16),
            ],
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
            FieldLabel(_isGoal ? 'Saving Account *' : 'Select Category *'),
            if (_isGoal)
              DropdownBox<String>(
                value: _accountId,
                options: _savingAccounts(),
                onChanged: (id) => setState(() => _accountId = id),
                validator: _validateAccount,
              )
            else
              CategoryDropdown(
                type: RecordType.expense,
                value: _category,
                onChanged: (category) => setState(() => _category = category),
                validator: _validateCategory,
              ),
            const SizedBox(height: 16),
            FieldLabel(_isGoal ? 'Target *' : 'Limit *'),
            MoneyRow(
              controller: _limitController,
              currency: _currency,
              validator: _validateLimit,
              onCurrencyChanged: _changeCurrency,
            ),
            const SizedBox(height: 16),
            const FieldLabel('Start Date *'),
            DateTimeButtons(
              value: _start,
              firstDate: DateTime(2020),
              lastDate: lastDate,
              onChanged: (start) => setState(() => _start = start),
            ),
            const SizedBox(height: 16),
            const FieldLabel('End Date *'),
            DateTimeButtons(
              value: _end,
              firstDate: DateUtils.dateOnly(now),
              lastDate: lastDate,
              onChanged: (end) => setState(() => _end = end),
            ),
            if (dateError != null) ErrorText(dateError, left: 16),
            const SizedBox(height: 16),
            const FieldLabel('Note'),
            TextFormField(
              controller: _noteController,
              minLines: 3, // the same size as in Add Record
              maxLines: 3,
              decoration: boxDecoration('Add note'),
            ),
            const SizedBox(height: 32),
            if (_isEditing)
              ButtonPair(
                leftLabel: 'Discard',
                onLeft: () => Navigator.of(context).pop(),
                rightLabel: 'Save',
                onRight: _save,
              )
            else
              Center(
                child: FilledButton(
                  onPressed: _save,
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
    );
  }
}
