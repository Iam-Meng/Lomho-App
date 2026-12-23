import 'package:flutter/material.dart';

import '../../../model/account.dart';
import '../../../model/calculator.dart';
import '../../../model/category.dart';
import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../../service/setting_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/date_time_buttons.dart';
import '../../widgets/error_message.dart';
import '../../widgets/money_field.dart';
import '../../widgets/tab_button.dart';
import 'widget/add_record_header.dart';
import 'widget/amount_box.dart';
import 'widget/calculator_keypad.dart';
import 'widget/category_picker.dart';
import 'widget/note_box.dart';
import 'widget/small_dropdown.dart';

/// The screen for a new expense or income.
class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({super.key});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  RecordType _type = RecordType.expense;
  Account? _account;
  Category? _category;
  bool _hasError = false; // true when the check button found a mistake
  bool _isSaved = false; // true when the record was added
  final Calculator _calculator = Calculator(); // the amount and currency
  DateTime _date = DateTime.now(); // the date and time of the record
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCurrency();
    // Starts with the default account, if there is one
    for (final account in accountService.getAll()) {
      if (account.isDefault) _account = account;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  // Starts with the default currency chosen in Settings.
  Future<void> _loadCurrency() async {
    final currency = await SettingsService().loadCurrency();
    if (!mounted) return;
    setState(() {
      _calculator.currency = currency;
    });
  }

  void _pressKey(String key) {
    String? error;
    setState(() {
      error = _calculator.press(key);
    });
    if (error != null) showErrorMessage(context, error!);
  }

  void _changeCurrency(Currency currency) {
    setState(() {
      _calculator.changeCurrency(currency);
    });
  }

  // The amount as a number, null when it is not a number
  int? _readAmount() => _calculator.currency.parse(_calculator.amount);

  // The errors below are for Expense and Income. null means no error.
  String? _checkAccount() {
    if (_account != null) return null;
    if (accountService.getAll().isEmpty) {
      return 'Create an account first';
    }
    return 'Choose an account';
  }

  String? _checkCategory() {
    if (_category == null) return 'Choose a category';
    return null;
  }

  String? _checkAmount() {
    if (_calculator.isCalculating && _calculator.amount.isNotEmpty) {
      return 'Press = first';
    }
    return amountError(_calculator.amount, _calculator.currency) ??
        _checkBalance();
  }

  // Runs every time the screen updates, so the user sees it while typing
  String? _checkBalance() {
    final amount = _readAmount();
    // After saving, the balance is already lower, so we stop checking
    if (_isSaved || _account == null || amount == null) return null;
    if (_type != RecordType.expense) return null;

    final balance = accountService.getBalance(
      _account!.id,
      _calculator.currency,
    );
    if (amount > balance) return 'Not enough balance';
    return null;
  }

  void _changeType(RecordType type) {
    setState(() {
      _type = type;
      _category = null; // Expense and Income have different categories
      _hasError = false;
    });
  }

  // The check button at the top
  void _save() {
    final bool isValid =
        _checkAccount() == null &&
        _checkCategory() == null &&
        _checkAmount() == null;
    setState(() {
      _hasError = !isValid;
      _isSaved = isValid;
    });
    if (!isValid) return;

    recordService.addRecord(
      accountId: _account!.id,
      category: _category!,
      currency: _calculator.currency,
      amount: _readAmount()!,
      date: withoutSeconds(_date),
      note: _noteController.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // The phone keyboard is open while the user types a note
    final bool isTypingNote = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AddRecordHeader(onSave: _save),
            _buildTabs(),
            Expanded(child: _buildRecordForm()),
            // Outside the scrolling part, so the amount is always visible
            AmountBox(
              text: _calculator.amount.isEmpty
                  ? ''
                  : '${_calculator.currency.name.toUpperCase()} ${_calculator.text}',
              operation: _calculator.operationText,
              error: _hasError ? _checkAmount() : _checkBalance(),
              isActive: !isTypingNote,
              onDeleteDigit: () => _pressKey('delete'),
            ),
            // No space for the calculator and the keyboard together
            if (!isTypingNote) CalculatorKeypad(onKeyPressed: _pressKey),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          for (final type in const [RecordType.expense, RecordType.income])
            Expanded(
              child: TabButton(
                label: type == RecordType.expense ? 'Expense' : 'Income',
                isSelected: _type == type,
                onPressed: () => _changeType(type),
              ),
            ),
        ],
      ),
    );
  }

  // The boxes of Expense and Income, above the amount
  Widget _buildRecordForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SmallDropdown<Account>(
                  label: 'Account',
                  value: _account,
                  options: {
                    for (final account in accountService.getAll())
                      account: _buildOption(account.name),
                  },
                  error: _hasError ? _checkAccount() : null,
                  onChanged: (account) => setState(() => _account = account),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CategoryPicker(
                  type: _type,
                  value: _category,
                  error: _hasError ? _checkCategory() : null,
                  onChanged: (category) => setState(() => _category = category),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildLabel('Currency'),
          _buildCurrency(),
          const SizedBox(height: 12),
          _buildLabel('Date and Time'),
          DateTimeButtons(
            value: _date,
            firstDate: DateTime(2020),
            lastDate: DateTime(2030, 12, 31),
            onChanged: (date) => setState(() => _date = date),
          ),
          const SizedBox(height: 12),
          NoteBox(controller: _noteController),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Two boxes, USD and KHR. The chosen one is dark.
  Widget _buildCurrency() {
    return Row(
      children: [
        for (final currency in Currency.values)
          Expanded(
            child: SizedBox(
              height: 44, // the same as the Account box
              child: TabButton(
                label: '${currency.name.toUpperCase()}  ${currency.symbol}',
                isSelected: _calculator.currency == currency,
                onPressed: () => _changeCurrency(currency),
              ),
            ),
          ),
      ],
    );
  }

  // A long name ends with ...
  Widget _buildOption(String text) {
    return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
  }
}
