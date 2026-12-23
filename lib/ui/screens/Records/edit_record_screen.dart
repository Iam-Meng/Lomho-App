import 'package:flutter/material.dart';

import '../../../model/category.dart';
import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../theme/app_colors.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_time_buttons.dart';
import '../../widgets/dropdown_box.dart';
import '../../widgets/error_message.dart';
import '../../widgets/form_style.dart';
import '../../widgets/money_field.dart';
import '../../widgets/title_bar.dart';

/// The form to change or delete one record.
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
        date: withoutSeconds(_date),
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
    final lastYear = _date.year > 2030 ? _date.year : 2030;

    return Scaffold(
      appBar: titleBar('Edit Record'),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ScrollForm(
                formKey: _formKey,
                hasError: _hasError,
                children: [
                  const FieldLabel('Amount and Currency *'),
                  MoneyRow(
                    controller: _amountController,
                    currency: _currency,
                    validator: (value) => amountError(value!, _currency),
                    onCurrencyChanged: _changeCurrency,
                  ),
                  const SizedBox(height: 16),
                  const FieldLabel('Category *'),
                  CategoryDropdown(
                    type: _record.type,
                    value: _category,
                    onChanged: (category) =>
                        setState(() => _category = category),
                  ),
                  const SizedBox(height: 16),
                  const FieldLabel('Account *'),
                  DropdownBox<String>(
                    value: _accountId,
                    options: {
                      for (final account in accountService.getAll())
                        account.id: account.name,
                    },
                    onChanged: (id) => setState(() => _accountId = id!),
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
                    onChanged: (date) => setState(() => _date = date),
                  ),
                ],
              ),
            ),
            _buildButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          _buildButton(
            'Back',
            AppColors.textPrimary,
            () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
          _buildButton('Delete', AppColors.expense, _delete),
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
    );
  }

  Widget _buildButton(String label, Color color, VoidCallback onPressed) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: color,
          side: const BorderSide(color: AppColors.border),
        ),
        child: Text(label),
      ),
    );
  }
}
