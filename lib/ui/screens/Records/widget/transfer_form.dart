import 'package:flutter/material.dart';

import '../../../../model/account.dart';
import '../../../../model/currency.dart';
import '../../../../service/app_services.dart';
import '../../../../service/setting_service.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/currency_selector.dart';
import '../../../widgets/dropdown_box.dart';
import '../../../widgets/form_style.dart';

/// The Transfer tab of Add Record.
/// Moves money to another account, or changes $ to ៛ inside one account.
class TransferForm extends StatefulWidget {
  const TransferForm({
    super.key,
    required this.amount,
    required this.isCalculating,
    required this.onDeleteDigit,
    required this.currency,
    required this.onCurrencyChanged,
    required this.dateAndNote,
  });

  // The amount and its currency belong to the calculator in Add Record
  final String amount;
  final bool isCalculating; // true after + - * / until the user taps =
  final VoidCallback onDeleteDigit;
  final Currency currency; // the money leaves in this currency
  final ValueChanged<Currency> onCurrencyChanged;

  // The date, time and note boxes, made by the Add Record screen
  final Widget dateAndNote;

  @override
  State<TransferForm> createState() => TransferFormState();
}

class TransferFormState extends State<TransferForm> {
  final _formKey = GlobalKey<FormState>();
  bool _hasError = false; // true when Save found a mistake
  bool _isSaved = false; // true when the money was moved
  final ScrollController _scrollController = ScrollController();
  Account? _from;
  Account? _to;
  late Currency _toCurrency; // the money arrives in this currency

  @override
  void initState() {
    super.initState();
    _toCurrency = widget.currency;
    // Starts with the default account, if there is one
    for (final account in accountService.getAll()) {
      if (account.isDefault) _from = account;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _changeFromCurrency(Currency currency) {
    // No conversion chosen yet, so both sides change together
    if (_toCurrency == widget.currency) _toCurrency = currency;
    widget.onCurrencyChanged(currency);
  }

  String? _validateFrom(Account? account) {
    if (account == null) return 'Choose an account';
    return null;
  }

  String? _validateTo(Account? account) {
    if (account == null) return 'Choose an account';
    if (account == _from && widget.currency == _toCurrency) {
      return 'Choose a different account or currency';
    }
    return null;
  }

  String? _validateAmount() {
    if (widget.amount.isEmpty) return 'Amount is required';
    if (widget.isCalculating) return 'Press = first';
    final amount = widget.currency.parse(widget.amount);
    if (amount == null) return 'Enter a number';
    if (amount <= 0) return 'Amount must be more than 0';
    if (accountService.convert(amount, widget.currency, _toCurrency) == 0) {
      return 'Amount is too small';
    }
    return _checkBalance();
  }

  // Runs every time the screen updates, so the user sees it while typing
  String? _checkBalance() {
    final amount = widget.currency.parse(widget.amount);
    // After saving, the balance is already lower, so we stop checking
    if (_isSaved || _from == null || amount == null) return null;

    final balance = accountService.getBalance(_from!.id, widget.currency);
    if (amount > balance) return 'Not enough balance';
    return null;
  }

  // The money the other side gets, for example ៛41,000
  String _buildReceivedText() {
    final amount = widget.currency.parse(widget.amount);
    if (amount == null || amount < 0) return '-';
    final received = accountService.convert(
      amount,
      widget.currency,
      _toCurrency,
    );
    return _toCurrency.format(received);
  }

  // Goes back to the top, where the amount and its error are
  void showAmount() {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  // Called by the check button of Add Record
  void save() {
    if (accountService.getAll().isEmpty) return; // nothing to save
    showAmount();
    final bool isValid = _formKey.currentState!.validate();
    setState(() {
      _hasError = !isValid;
      _isSaved = isValid;
    });
    if (!isValid) return;

    accountService.transfer(
      fromId: _from!.id,
      toId: _to!.id,
      fromCurrency: widget.currency,
      toCurrency: _toCurrency,
      amount: widget.currency.parse(widget.amount)!,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (accountService.getAll().isEmpty) {
      return const Center(
        child: Text(
          'Create an account first, in Settings',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return Form(
      key: _formKey,
      // After a mistake, errors go away while the user fixes them
      autovalidateMode: _hasError
          ? AutovalidateMode.always
          : AutovalidateMode.disabled,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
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
            const SizedBox(height: 10),
            _buildMoneyRow(
              title: 'Amount *',
              box: _buildAmountBox(),
              currency: widget.currency,
              onCurrencyChanged: _changeFromCurrency,
            ),
            const SizedBox(height: 10),
            _buildMoneyRow(
              title: 'Receive',
              subtitle:
                  '\$1 = ${Currency.khr.formatNumber(SettingsService.exchangeRate)}៛',
              box: InputDecorator(
                decoration: boxDecoration(''),
                child: Text(_buildReceivedText(), maxLines: 1),
              ),
              currency: _toCurrency,
              onCurrencyChanged: (currency) {
                setState(() {
                  _toCurrency = currency;
                });
              },
            ),
            const SizedBox(height: 10),
            widget.dateAndNote,
          ],
        ),
      ),
    );
  }

  // A title, a box and the $ / ៛ buttons. Used by Amount and Receive.
  Widget _buildMoneyRow({
    required String title,
    String subtitle = '',
    required Widget box,
    required Currency currency,
    required ValueChanged<Currency> onCurrencyChanged,
  }) {
    return Row(
      // Amount: stays on the line of the text when an error shows below.
      // Receive: its two lines of text are in the middle of the box.
      crossAxisAlignment: subtitle.isEmpty
          ? CrossAxisAlignment.baseline
          : CrossAxisAlignment.center,
      textBaseline: TextBaseline.alphabetic,
      children: [
        SizedBox(
          width: 76,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
        Expanded(child: box),
        const SizedBox(width: 8),
        CurrencySelector(selected: currency, onChanged: onCurrencyChanged),
      ],
    );
  }

  // Shows what the user enters with the calculator, so it opens no keyboard.
  Widget _buildAmountBox() {
    return FormField<String>(
      validator: (_) => _validateAmount(),
      forceErrorText: _checkBalance(),
      builder: (field) => InputDecorator(
        decoration: boxDecoration('').copyWith(
          errorText: field.errorText,
          suffixIcon: IconButton(
            tooltip: 'Delete last digit',
            onPressed: widget.onDeleteDigit,
            icon: const Icon(Icons.backspace_outlined, size: 20),
            color: AppColors.textSecondary,
          ),
        ),
        child: Text(
          widget.amount.isEmpty ? 'Enter' : widget.amount,
          maxLines: 1,
          style: TextStyle(
            color: widget.amount.isEmpty
                ? AppColors.textSecondary
                : AppColors.textPrimary,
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
        const SizedBox(height: 4),
        _buildBalance('USD:', usd),
        _buildBalance('KHR:', khr),
      ],
    );
  }

  // The label has a fixed width, so the amounts start at the same place.
  Widget _buildBalance(String label, String amount) {
    const style = TextStyle(fontSize: 13);

    return Row(
      children: [
        SizedBox(width: 40, child: Text(label, style: style)),
        Expanded(child: Text(amount, style: style)),
      ],
    );
  }
}
