import 'package:flutter/material.dart';

import '../../../../model/account.dart';
import '../../../../model/category.dart';
import '../../../../model/currency.dart';
import '../../../../service/app_services.dart';
import '../../../../service/setting_service.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/error_message.dart';
import 'transfer_form.dart';

enum _RecordKind { expense, income, transfer }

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
  String _amount = '';
  static const int _maxWholeDigits = 10;
  static const int _maxDecimalDigits = 2;
  String _currency = 'USD';
  double? _storedValue;
  String? _pendingOperator;
  bool _replaceAmountOnNextDigit = false;
  // The date and time of the record. Both start at "right now".
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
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
      _currency = currency == Currency.khr ? 'KHR' : 'USD';
    });
  }

  // Opens a calendar so the user can choose a day.
  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020), // earliest year the user can pick
      lastDate: DateTime(2030, 12, 31), // latest day the user can pick
    );

    // picked is null when the user presses Cancel
    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  // Opens a box where the user types the hour and minute.
  Future<void> _pickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _time,
      initialEntryMode:
          TimePickerEntryMode.inputOnly, // type the time, no clock
    );

    if (picked != null) {
      setState(() {
        _time = picked;
      });
    }
  }

  void _pressKey(String key) {
    String? errorMessage;

    setState(() {
      if (key == 'delete') {
        if (_pendingOperator != null && _replaceAmountOnNextDigit) {
          _amount = '';
          _replaceAmountOnNextDigit = false;
        } else if (_amount.isNotEmpty) {
          _amount = _amount.substring(0, _amount.length - 1);
        }
        return;
      }

      if (key == '+' || key == '-' || key == '*' || key == '/') {
        final value = double.tryParse(_amount);
        if (value == null) return;

        final pendingOperator = _pendingOperator;
        final storedValue = _storedValue;
        if (pendingOperator != null &&
            storedValue != null &&
            !_replaceAmountOnNextDigit) {
          final result = _calculate(storedValue, pendingOperator, value);
          if (result == null) {
            errorMessage = 'Cannot divide by zero';
            return;
          }
          final formattedResult = _formatCalculationResult(result);
          if (formattedResult == null) {
            errorMessage = 'Amount is too long';
            return;
          }
          _amount = formattedResult;
          _storedValue = double.parse(formattedResult);
        } else {
          _storedValue = value;
        }
        _pendingOperator = key;
        _replaceAmountOnNextDigit = true;
        return;
      }

      if (key == '=') {
        final value = double.tryParse(_amount);
        if (_pendingOperator == null ||
            _storedValue == null ||
            value == null ||
            _replaceAmountOnNextDigit) {
          return;
        }

        final result = _calculate(_storedValue!, _pendingOperator!, value);
        if (result == null) {
          errorMessage = 'Cannot divide by zero';
          return;
        }
        final formattedResult = _formatCalculationResult(result);
        if (formattedResult == null) {
          errorMessage = 'Amount is too long';
          return;
        }
        _amount = formattedResult;
        _storedValue = null;
        _pendingOperator = null;
        _replaceAmountOnNextDigit = true;
        return;
      }

      if (key == '.') {
        if (_currency == 'USD') {
          if (_replaceAmountOnNextDigit) {
            const nextAmount = '0.';
            if (_isAmountWithinLimit(nextAmount)) {
              _amount = '0.';
              _replaceAmountOnNextDigit = false;
            }
          } else if (!_amount.contains('.')) {
            final nextAmount = switch (_amount) {
              '' => '0.',
              '-' => '-0.',
              _ => '$_amount.',
            };
            if (_isAmountWithinLimit(nextAmount)) _amount = nextAmount;
          }
        }
        return;
      }

      if (_replaceAmountOnNextDigit) {
        if (!_isAmountWithinLimit(key)) return;
        _amount = key;
        _replaceAmountOnNextDigit = false;
        return;
      }

      if (_amount.contains('.')) {
        final decimalLength = _amount.length - _amount.indexOf('.') - 1;
        if (decimalLength >= _maxDecimalDigits) return;
      }
      // replace a lone leading 0 so we never get "05" or "00"
      final nextAmount = _amount == '0' ? key : '$_amount$key';
      if (!_isAmountWithinLimit(nextAmount)) return;
      _amount = nextAmount;
    });

    _transferKey.currentState?.showAmount();

    if (errorMessage != null) {
      showErrorMessage(context, errorMessage!);
    }
  }

  void _changeCurrency(String currency) {
    setState(() {
      _currency = currency;
      _storedValue = null;
      _pendingOperator = null;
      _replaceAmountOnNextDigit = false;
      // KHR has no decimals: drop them when switching from USD
      if (_currency == 'KHR') _amount = _amount.split('.').first;
    });
  }

  Currency get _selectedCurrency =>
      _currency == 'KHR' ? Currency.khr : Currency.usd;

  // The errors below are for Expense and Income. null means no error.
  String? _checkAccount() {
    if (_account != null) return null;
    if (accountService.getAll().isEmpty) {
      return 'Create an account first, in Settings';
    }
    return 'Choose an account';
  }

  String? _checkCategory() {
    if (_category == null) return 'Choose a category';
    return null;
  }

  String? _checkAmount() {
    if (_amount.isEmpty) return 'Amount is required';
    if (_pendingOperator != null) return 'Press = first';
    final amount = _selectedCurrency.parse(_amount);
    if (amount == null) return 'Enter a number';
    if (amount <= 0) return 'Amount must be more than 0';
    return _checkBalance();
  }

  // Runs every time the screen updates, so the user sees it while typing
  String? _checkBalance() {
    final amount = _selectedCurrency.parse(_amount);
    // After saving, the balance is already lower, so we stop checking
    if (_isSaved || _account == null || amount == null) return null;
    if (_kind != _RecordKind.expense) return null;

    final balance = accountService.getBalance(_account!.id, _selectedCurrency);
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
      currency: _selectedCurrency,
      amount: _selectedCurrency.parse(_amount)!,
      date: DateTime(
        _date.year,
        _date.month,
        _date.day,
        _time.hour,
        _time.minute,
      ),
      note: _noteController.text.trim(),
    );
    Navigator.of(context).pop();
  }

  double? _calculate(double left, String operator, double right) {
    return switch (operator) {
      '+' => left + right,
      '-' => left - right,
      '*' => left * right,
      '/' => right == 0 ? null : left / right,
      _ => null,
    };
  }

  String? _formatCalculationResult(double result) {
    if (!result.isFinite || result.abs() >= 10000000000) return null;

    final formatted = _currency == 'KHR'
        ? result.round().toString()
        : result.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    final normalized = formatted == '-0' ? '0' : formatted;
    return _isAmountWithinLimit(normalized) ? normalized : null;
  }

  bool _isAmountWithinLimit(String amount) {
    final unsignedAmount = amount.startsWith('-')
        ? amount.substring(1)
        : amount;
    final decimalIndex = unsignedAmount.indexOf('.');
    final wholeDigits = decimalIndex == -1
        ? unsignedAmount.length
        : decimalIndex;
    final decimalDigits = decimalIndex == -1
        ? 0
        : unsignedAmount.length - decimalIndex - 1;

    return wholeDigits <= _maxWholeDigits && decimalDigits <= _maxDecimalDigits;
  }

  // Shows Riel with commas: 100000 becomes 100,000
  String _buildAmountText() {
    final number = int.tryParse(_amount);
    if (_currency == 'KHR' && number != null) {
      return Currency.khr.formatNumber(number);
    }
    return _amount;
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
            _buildTypeSelector(),
            if (_kind == _RecordKind.transfer) ...[
              Expanded(
                child: TransferForm(
                  key: _transferKey,
                  amount: _buildAmountText(),
                  isCalculating: _pendingOperator != null,
                  onDeleteDigit: () => _pressKey('delete'),
                  currency: _selectedCurrency,
                  onCurrencyChanged: (currency) =>
                      _changeCurrency(currency == Currency.khr ? 'KHR' : 'USD'),
                  dateAndNote: _buildDateAndNote(),
                ),
              ),
            ] else ...[
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _buildDropdown<Account>(
                              label: 'Account',
                              value: _account,
                              options: {
                                for (final account in accountService.getAll())
                                  account: account.name,
                              },
                              error: _hasError ? _checkAccount() : null,
                              onChanged: (account) {
                                setState(() {
                                  _account = account;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 4,
                            child: _buildDropdown<String>(
                              label: 'Currency',
                              value: _currency,
                              options: const {'USD': 'USD', 'KHR': 'KHR'},
                              onChanged: _changeCurrency,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 5,
                            child: _buildDropdown<Category>(
                              label: 'Category',
                              value: _category,
                              options: {
                                for (final category in categories)
                                  if (category.type == _recordType)
                                    category: category.name,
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
                ),
              ),
              // Outside the scrolling part, so the amount is always visible
              _buildAmountBox(),
            ],
            // No space for the calculator and the keyboard together
            if (!isTypingNote) SizedBox(height: 216, child: _buildKeypad()),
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

  // Shows the amount from the calculator, with its error below.
  Widget _buildAmountBox() {
    final String? error = _hasError ? _checkAmount() : _checkBalance();
    final Color errorColor = Theme.of(context).colorScheme.error;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(
                color: error == null ? AppColors.border : errorColor,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _amount.isEmpty
                        ? 'Enter Amount'
                        : '$_currency ${_buildAmountText()}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _amount.isEmpty
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                      fontSize: _amount.isEmpty ? 17 : 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete last digit',
                  onPressed: () => _pressKey('delete'),
                  icon: const Icon(Icons.backspace_outlined),
                  color: AppColors.textSecondary,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          if (error != null) _buildError(error),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 2),
      child: Text(
        error,
        style: TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          for (final kind in _RecordKind.values)
            Expanded(
              child: _TypeButton(
                label: switch (kind) {
                  _RecordKind.expense => 'Expense',
                  _RecordKind.income => 'Income',
                  _RecordKind.transfer => 'Transfer',
                },
                selected: _kind == kind,
                onPressed: () => _changeKind(kind),
              ),
            ),
        ],
      ),
    );
  }

  // The date, the time and the note. All three tabs use them.
  Widget _buildDateAndNote() {
    // Same look as the Account / Currency / Category boxes
    final ButtonStyle pickerStyle = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(44),
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary, // text color
      iconColor: AppColors.textSecondary, // icon color, same grey as the arrows
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 13),
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickDate,
                style: pickerStyle,
                icon: const Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: Colors.black,
                ),
                label: Text(
                  '${_date.day}/${_date.month}/${_date.year}',
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickTime,
                style: pickerStyle,
                icon: const Icon(
                  Icons.access_time,
                  size: 18,
                  color: Colors.black,
                ),
                label: Text(_time.format(context)),
              ),
            ),
          ],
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

  // One of the three small dropdowns: Account, Currency and Category.
  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required Map<T, String> options, // each value and the text to show for it
    required ValueChanged<T> onChanged,
    String? error,
  }) {
    final Color errorColor = Theme.of(context).colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          height: 44,
          // With 16, the open list has the same width as the box
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(
              color: error == null ? AppColors.border : errorColor,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              hint: const Text('Select'),
              isExpanded: true,
              dropdownColor: AppColors.surface,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.textSecondary,
                size: 18,
              ),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
              items: [
                for (final option in options.keys)
                  DropdownMenuItem(
                    value: option,
                    child: Text(
                      options[option]!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (newValue) {
                if (newValue != null) onChanged(newValue);
              },
            ),
          ),
        ),
        if (error != null) _buildError(error),
      ],
    );
  }

  Widget _buildKeypad() {
    const keys = [
      ['+', '7', '8', '9'],
      ['-', '4', '5', '6'],
      ['*', '1', '2', '3'],
      ['/', '.', '0', '='],
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          for (final row in keys)
            Expanded(
              child: Row(
                children: [
                  for (final key in row)
                    Expanded(
                      child: _KeypadButton(
                        label: key,
                        onPressed: () => _pressKey(key),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: selected ? Colors.white : AppColors.textPrimary,
          backgroundColor: selected ? AppColors.navy : AppColors.surface,
          side: BorderSide(color: selected ? AppColors.navy : AppColors.border),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            border: Border(
              right: BorderSide(color: AppColors.border),
              bottom: BorderSide(color: AppColors.border),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
