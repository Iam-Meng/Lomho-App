import 'package:flutter/material.dart';

import '../../../model/account.dart';
import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../../service/setting_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/button_pair.dart';
import '../../widgets/currency_selector.dart';
import '../../widgets/dropdown_box.dart';
import '../../widgets/error_message.dart';
import '../../widgets/form_style.dart';
import '../../widgets/money_field.dart';

/// Used for both Create New Account and Edit Bank Account.
class AccountFormScreen extends StatefulWidget {
  const AccountFormScreen({super.key, this.accountId});

  final String? accountId; // null when we create a new account

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _hasError = false; // true when Save found a mistake
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usdController = TextEditingController();
  final TextEditingController _khrController = TextEditingController();
  AccountType? _type; // null until the user chooses one
  bool _isDefault = false;
  Currency _currency = Currency.usd;

  bool get _isEditing => widget.accountId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _fillForm();
    } else {
      _loadCurrency();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usdController.dispose();
    _khrController.dispose();
    super.dispose();
  }

  // Edit: starts with the current values of the account.
  void _fillForm() {
    final account = storage.getAccount(widget.accountId!);
    final usd = account.balanceOf(Currency.usd);
    final khr = account.balanceOf(Currency.khr);
    _nameController.text = account.name;
    _usdController.text = Currency.usd.formatNumber(usd);
    _khrController.text = Currency.khr.formatNumber(khr);
    _type = account.type;
    _isDefault = account.isDefault;
    _currency = account.currency;
  }

  // Create: starts with the default currency chosen in Settings.
  Future<void> _loadCurrency() async {
    final currency = await SettingsService().loadCurrency();
    if (!mounted) return;
    setState(() {
      _currency = currency;
    });
  }

  String? _validateName(String? value) {
    if (value!.trim().isEmpty) return 'Account name is required';
    // When editing, the account can keep its own name
    if (accountService.isNameTaken(value, exceptId: widget.accountId)) {
      return 'Account name already exists';
    }
    return null;
  }

  // One box can stay empty (it counts as 0), but not both.
  String? _validateBalance(String? value) {
    if (_usdController.text.isEmpty && _khrController.text.isEmpty) {
      return 'Balance is required';
    }
    if (value!.isNotEmpty && Currency.usd.parse(value) == null) {
      return 'Enter a number';
    }
    return null;
  }

  void _save() {
    final bool isValid = _formKey.currentState!.validate();
    setState(() {
      _hasError = !isValid;
    });
    if (!isValid) return;

    // An empty box gives null, so we use 0
    final balance = {
      Currency.usd: Currency.usd.parse(_usdController.text) ?? 0,
      Currency.khr: Currency.khr.parse(_khrController.text) ?? 0,
    };

    if (_isEditing) {
      accountService.updateAccount(
        widget.accountId!,
        name: _nameController.text,
        balance: balance,
        type: _type!,
        currency: _currency,
        isDefault: _isDefault,
      );
    } else {
      accountService.createAccount(
        _nameController.text,
        openingBalance: balance,
        type: _type!,
        currency: _currency,
        isDefault: _isDefault,
      );
    }
    Navigator.of(context).pop();
  }

  // Asks the user first, then deletes the account.
  Future<void> _delete() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: const Text(
          'Are you sure you want to delete this account and its balance? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Back'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    // confirmed is null when the user taps outside the pop-up
    if (confirmed != true || !mounted) return;

    try {
      accountService.deleteAccount(widget.accountId!);
    } on StateError catch (error) {
      showErrorMessage(context, error.message); // the account has records
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          _isEditing ? 'Edit Bank Account' : 'Create New Account',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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
                const FieldLabel('Name *'),
                TextFormField(
                  controller: _nameController,
                  maxLength: 20,
                  decoration: boxDecoration('e.g. ABA'),
                  validator: _validateName,
                ),
                const SizedBox(height: 16),
                const FieldLabel('Balance *'),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: MoneyField(
                        controller: _usdController,
                        currency: Currency.usd,
                        validator: _validateBalance,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MoneyField(
                        controller: _khrController,
                        currency: Currency.khr,
                        validator: _validateBalance,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const FieldLabel('Account Type *'),
                DropdownBox<AccountType>(
                  value: _type,
                  options: {
                    for (final type in AccountType.values) type: type.label,
                  },
                  onChanged: (value) => _type = value,
                  validator: (value) =>
                      value == null ? 'Account type is required' : null,
                ),
                const SizedBox(height: 16),
                const FieldLabel('Default and Currency'),
                Row(
                  children: [
                    Expanded(
                      child: DropdownBox<bool>(
                        value: _isDefault,
                        options: const {true: 'Default', false: 'Not Default'},
                        onChanged: (value) => _isDefault = value!,
                      ),
                    ),
                    const SizedBox(width: 12),
                    CurrencySelector(
                      selected: _currency,
                      onChanged: (currency) {
                        setState(() {
                          _currency = currency;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                ButtonPair(
                  leftLabel: _isEditing ? 'Delete' : 'Discard',
                  leftColor: _isEditing
                      ? AppColors.expense
                      : AppColors.textPrimary,
                  onLeft: _isEditing
                      ? _delete
                      : () => Navigator.of(context).pop(),
                  rightLabel: 'Save',
                  onRight: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
