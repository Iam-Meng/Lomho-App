import 'package:flutter/material.dart';

import '../../../model/account.dart';
import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../../service/setting_service.dart';
import '../../widgets/button_pair.dart';
import '../../widgets/currency_selector.dart';
import '../../widgets/dropdown_box.dart';
import '../../widgets/form_style.dart';
import '../../widgets/money_field.dart';

/// Moves money to another account, or changes $ to ៛ inside one account.
class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _hasError = false; // true when Save found a mistake
  bool _isSaved = false; // true when the money was moved
  final TextEditingController _amountController = TextEditingController();
  Account? _from;
  Account? _to;
  Currency _fromCurrency = Currency.usd; // the money leaves in this currency
  Currency _toCurrency = Currency.usd; // and arrives in this one

  @override
  void initState() {
    super.initState();
    // Starts with the default account, if there is one
    for (final account in accountService.getAll()) {
      if (account.isDefault) {
        _from = account;
        _fromCurrency = account.currency;
        _toCurrency = account.currency;
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _changeFromCurrency(Currency currency) {
    setState(() {
      // No conversion chosen yet, so both sides change together
      if (_toCurrency == _fromCurrency) _toCurrency = currency;
      _fromCurrency = currency;
      // USD has no commas and Riel has no decimals, so we write it again
      String text = _amountController.text.replaceAll(',', '');
      if (currency == Currency.khr && text.isNotEmpty) {
        final number = int.tryParse(text.split('.').first) ?? 0;
        text = Currency.khr.formatNumber(number);
      }
      _amountController.text = text;
    });
  }

  String? _validateFrom(Account? account) {
    if (account == null) return 'Choose an account';
    return null;
  }

  String? _validateTo(Account? account) {
    if (account == null) return 'Choose an account';
    if (account == _from && _fromCurrency == _toCurrency) {
      return 'Choose a different account or currency';
    }
    return null;
  }

  String? _validateAmount(String? value) {
    if (value!.isEmpty) return 'Amount is required';
    final amount = _fromCurrency.parse(value);
    if (amount == null) return 'Enter a number';
    if (amount == 0) return 'Amount must be more than 0';
    if (accountService.convert(amount, _fromCurrency, _toCurrency) == 0) {
      return 'Amount is too small';
    }
    return _checkBalance();
  }

  // Runs every time the screen updates, so the user sees it while typing
  String? _checkBalance() {
    final amount = _fromCurrency.parse(_amountController.text);
    // After saving, the balance is already lower, so we stop checking
    if (_isSaved || _from == null || amount == null) return null;

    final balance = accountService.getBalance(_from!.id, _fromCurrency);
    if (amount > balance) return 'Not enough balance';
    return null;
  }

  // The money the other side gets, for example ៛41,000
  String _buildReceivedText() {
    final amount = _fromCurrency.parse(_amountController.text);
    if (amount == null) return '-';
    final received = accountService.convert(amount, _fromCurrency, _toCurrency);
    return _toCurrency.format(received);
  }

  void _save() {
    final bool isValid = _formKey.currentState!.validate();
    setState(() {
      _hasError = !isValid;
      _isSaved = isValid;
    });
    if (!isValid) return;

    accountService.transfer(
      fromId: _from!.id,
      toId: _to!.id,
      fromCurrency: _fromCurrency,
      toCurrency: _toCurrency,
      amount: _fromCurrency.parse(_amountController.text)!,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Transfer',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            // Updates the Receive box and the balance check while typing
            onChanged: () => setState(() {}),
            // After a mistake, errors go away while the user fixes them
            autovalidateMode: _hasError
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildAccountField(
                        label: 'From *',
                        account: _from,
                        validator: _validateFrom,
                        onChanged: (account) {
                          setState(() {
                            _from = account;
                          });
                          _changeFromCurrency(account!.currency);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildAccountField(
                        label: 'To *',
                        account: _to,
                        validator: _validateTo,
                        onChanged: (account) {
                          setState(() {
                            _to = account;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const FieldLabel('Amount *'),
                Row(
                  // The buttons stay on the line of the amount text,
                  // also when an error shows below the box
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: MoneyField(
                        controller: _amountController,
                        currency: _fromCurrency,
                        validator: _validateAmount,
                        instantError: _checkBalance(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    CurrencySelector(
                      selected: _fromCurrency,
                      onChanged: _changeFromCurrency,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FieldLabel(
                  'Receive (\$1 = '
                  '${Currency.khr.formatNumber(SettingsService.exchangeRate)}៛)',
                ),
                Row(
                  children: [
                    Expanded(
                      child: InputDecorator(
                        decoration: boxDecoration(''),
                        child: Text(
                          _buildReceivedText(),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    CurrencySelector(
                      selected: _toCurrency,
                      onChanged: (currency) {
                        setState(() {
                          _toCurrency = currency;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                ButtonPair(
                  leftLabel: 'Discard',
                  onLeft: () => Navigator.of(context).pop(),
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

  // A list to choose an account, with the balance of that account below it.
  Widget _buildAccountField({
    required String label,
    required Account? account,
    required String? Function(Account?) validator,
    required ValueChanged<Account?> onChanged,
  }) {
    String usd = '-';
    String khr = '-';
    if (account != null) {
      usd = Currency.usd.format(account.balanceOf(Currency.usd));
      khr = Currency.khr.format(account.balanceOf(Currency.khr));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        DropdownBox<Account>(
          value: account,
          options: {
            for (final item in accountService.getAll()) item: item.name,
          },
          onChanged: onChanged,
          validator: validator,
        ),
        const SizedBox(height: 8),
        Text('USD: $usd', style: const TextStyle(fontSize: 13)),
        Text('KHR: $khr', style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
