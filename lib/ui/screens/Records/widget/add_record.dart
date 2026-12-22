import 'package:flutter/material.dart';

import '../../../../model/account.dart';
import '../../../../model/calculator.dart';
import '../../../../model/category.dart';
import '../../../../model/currency.dart';
import '../../../../service/app_services.dart';
import '../../../../service/setting_service.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/date_time_buttons.dart';
import '../../../widgets/category_label.dart';
import '../../../widgets/error_message.dart';
import '../../../widgets/tab_button.dart';
import 'amount_box.dart';
import 'calculator_keypad.dart';
import 'small_dropdown.dart';
import 'transfer_form.dart';

enum _RecordKind { expense, income, transfer }

/// The screen for a new expense, income or transfer.
class AddRecord extends StatefulWidget {
  const AddRecord({super.key});

  @override
  State<AddRecord> createState() => _AddRecordState();
}

class _AddRecordState extends State<AddRecord> {
  _RecordKind _kind = _RecordKind.expense;
  Account? _account;
  Category? _category;
  bool _hasError = false; // true when the check button found a mistake
  bool _isSaved = false; // true when the record was added
  final Calculator _calculator = Calculator(); // the amount and currency
  DateTime _date = DateTime.now(); // the date and time of the record
  final TextEditingController _noteController = TextEditingController();
  // Lets this screen call save() and showAmount() of the Transfer tab
  final GlobalKey<TransferFormState> _transferKey = GlobalKey();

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
    _transferKey.currentState?.showAmount();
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
    if (_calculator.amount.isEmpty) return 'Amount is required';
    if (_calculator.isCalculating) return 'Press = first';
    final amount = _readAmount();
    if (amount == null) return 'Enter a number';
    if (amount <= 0) return 'Amount must be more than 0';
    return _checkBalance();
  }

  // Runs every time the screen updates, so the user sees it while typing
  String? _checkBalance() {
    final amount = _readAmount();
    // After saving, the balance is already lower, so we stop checking
    if (_isSaved || _account == null || amount == null) return null;
    if (_kind != _RecordKind.expense) return null;

    final balance = accountService.getBalance(
      _account!.id,
      _calculator.currency,
    );
    if (amount > balance) return 'Not enough balance';
    return null;
  }

  RecordType get _recordType =>
      _kind == _RecordKind.income ? RecordType.income : RecordType.expense;

  void _changeKind(_RecordKind kind) {
    setState(() {
      _kind = kind;
      _category = null; // Expense and Income have different categories
      _hasError = false;
    });
  }

  // The check button at the top
  void _save() {
    if (_kind == _RecordKind.transfer) {
      _transferKey.currentState!.save();
      return;
    }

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
      date: DateTime(
        _date.year,
        _date.month,
        _date.day,
        _date.hour,
        _date.minute,
      ),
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
            _buildHeader(context),
            _buildTabs(),
            if (_kind == _RecordKind.transfer)
              Expanded(child: _buildTransferForm())
            else ...[
              Expanded(child: _buildRecordForm()),
              // Outside the scrolling part, so the amount is always visible
              AmountBox(
                text: _calculator.amount.isEmpty
                    ? ''
                    : '${_calculator.currency.name.toUpperCase()} ${_calculator.text}',
                error: _hasError ? _checkAmount() : _checkBalance(),
                onDeleteDigit: () => _pressKey('delete'),
              ),
            ],
            // No space for the calculator and the keyboard together
            if (!isTypingNote) CalculatorKeypad(onKeyPressed: _pressKey),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 58,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close),
          ),
          const Expanded(
            child: Text(
              'Add Record',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Save',
            onPressed: _save,
            icon: const Icon(Icons.check),
            color: AppColors.navy,
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          for (final kind in _RecordKind.values)
            Expanded(
              child: TabButton(
                label: switch (kind) {
                  _RecordKind.expense => 'Expense',
                  _RecordKind.income => 'Income',
                  _RecordKind.transfer => 'Transfer',
                },
                isSelected: _kind == kind,
                onPressed: () => _changeKind(kind),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTransferForm() {
    return TransferForm(
      key: _transferKey,
      amount: _calculator.text,
      isCalculating: _calculator.isCalculating,
      onDeleteDigit: () => _pressKey('delete'),
      currency: _calculator.currency,
      onCurrencyChanged: _changeCurrency,
      dateAndNote: _buildDateAndNote(),
    );
  }

  // The boxes of Expense and Income, above the amount
  Widget _buildRecordForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: SmallDropdown<Account>(
                  label: 'Account',
                  value: _account,
                  options: {
                    for (final account in accountService.getAll())
                      account: _buildOption(account.name),
                  },
                  error: _hasError ? _checkAccount() : null,
                  onChanged: (account) {
                    setState(() {
                      _account = account;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 80,
                child: SmallDropdown<Currency>(
                  label: 'Currency',
                  value: _calculator.currency,
                  options: {
                    for (final currency in Currency.values)
                      currency: _buildOption(currency.name.toUpperCase()),
                  },
                  onChanged: _changeCurrency,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: SmallDropdown<Category>(
                  label: 'Category',
                  value: _category,
                  options: {
                    for (final category in categories)
                      if (category.type == _recordType)
                        category: CategoryLabel(category),
                  },
                  error: _hasError ? _checkCategory() : null,
                  onChanged: (category) {
                    setState(() {
                      _category = category;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDateAndNote(),
        ],
      ),
    );
  }

  // The date, the time and the note. All three tabs use them.
  Widget _buildDateAndNote() {
    return Column(
      children: [
        DateTimeButtons(
          value: _date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030, 12, 31),
          onChanged: (date) {
            setState(() {
              _date = date;
            });
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noteController,
          minLines: 3,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Add note',
            hintStyle: const TextStyle(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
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
