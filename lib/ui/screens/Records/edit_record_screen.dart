import 'package:flutter/material.dart';

import '../../../model/category.dart';
import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../theme/app_colors.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/currency_selector.dart';
import '../../widgets/date_time_buttons.dart';
import '../../widgets/dropdown_box.dart';
import '../../widgets/error_message.dart';
import '../../widgets/form_style.dart';
import '../../widgets/money_field.dart';

class EditRecordScreen extends StatefulWidget {
  const EditRecordScreen({
    super.key,
    required this.accountId,
    required this.recordId,
  });

  final String accountId;
  final String recordId;

  @override
  State<EditRecordScreen> createState() => _EditRecordScreenState();
}

class _EditRecordScreenState extends State<EditRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  late final _account = accountService.getAll().firstWhere(
    (account) => account.id == widget.accountId,
  );
  late final _record = _account.findRecord(widget.recordId);
  late String _accountId = widget.accountId;
  late Category _category = _record.category;
  late Currency _currency = _record.currency;
  late DateTime _date = _record.date;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _amountController.text = _record.currency.formatNumber(_record.amount);
    _noteController.text = _record.note;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    if (value == null || value.isEmpty) return 'Amount is required';
    final amount = _currency.parse(value);
    if (amount == null) return 'Enter a number';
    if (amount <= 0) return 'Amount must be more than 0';
    return null;
  }

  String? _validateCategory(Category? category) {
    if (category == null) return 'Choose a category';
    return null;
  }

  String? _validateAccount(String? accountId) {
    if (accountId == null) return 'Choose an account';
    return null;
  }

  void _changeCurrency(Currency currency) {
    setState(() {
      if (currency != _currency) _amountController.clear();
      _currency = currency;
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _hasError = true;
      });
      return;
    }

    try {
      recordService.updateRecord(
        fromAccountId: widget.accountId,
        recordId: widget.recordId,
        accountId: _accountId,
        category: _category,
        currency: _currency,
        amount: _currency.parse(_amountController.text)!,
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
    } on StateError catch (error) {
      showErrorMessage(context, error.message);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDialog(
      context,
      'Delete this record? This cannot be undone.',
    );
    if (!confirmed || !mounted) return;

    try {
      recordService.deleteRecord(widget.accountId, widget.recordId);
    } on StateError catch (error) {
      showErrorMessage(context, error.message);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesForType = categoryService
        .getAll()
        .where((category) => category.type == _record.type)
        .toList();
    final lastYear = _date.year > 2030 ? _date.year : 2030;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Edit Record',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _hasError
                      ? AutovalidateMode.always
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FieldLabel('Amount and Currency *'),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: MoneyField(
                              controller: _amountController,
                              currency: _currency,
                              validator: _validateAmount,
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
                      const FieldLabel('Category *'),
                      DropdownBox<Category>(
                        value: _category,
                        options: {
                          for (final category in categoriesForType)
                            category: category.name,
                        },
                        icons: {
                          for (final category in categoriesForType)
                            category: category.icon,
                        },
                        onChanged: (category) {
                          if (category == null) return;
                          setState(() {
                            _category = category;
                          });
                        },
                        validator: _validateCategory,
                      ),
                      const SizedBox(height: 16),
                      const FieldLabel('Account *'),
                      DropdownBox<String>(
                        value: _accountId,
                        options: {
                          for (final account in accountService.getAll())
                            account.id: account.name,
                        },
                        onChanged: (accountId) {
                          if (accountId == null) return;
                          setState(() {
                            _accountId = accountId;
                          });
                        },
                        validator: _validateAccount,
                      ),
                      const SizedBox(height: 16),
                      const FieldLabel('Note'),
                      TextFormField(
                        controller: _noteController,
                        minLines: 3,
                        maxLines: 3,
                        decoration: boxDecoration('Add note'),
                      ),
                      const SizedBox(height: 16),
                      const FieldLabel('Date and time *'),
                      DateTimeButtons(
                        value: _date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(lastYear, 12, 31),
                        onChanged: (date) {
                          setState(() {
                            _date = date;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _delete,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: AppColors.expense,
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: const Text('Delete'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
