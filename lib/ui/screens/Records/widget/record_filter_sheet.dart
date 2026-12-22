import 'package:flutter/material.dart';

import '../../../../model/category.dart';
import '../../../../model/currency.dart';
import '../../../../service/app_services.dart';
import '../../../widgets/button_pair.dart';
import '../../../widgets/dropdown_box.dart';
import '../../../widgets/form_style.dart';

/// What the user chose in the filter. An empty text means "All".
class RecordFilter {
  const RecordFilter({
    this.category = '',
    this.account = '',
    this.currency = '',
  });

  final String category; // for example Food
  final String account; // for example ABA
  final String currency; // USD or KHR

  bool get isEmpty => category == '' && account == '' && currency == '';
}

/// The panel that opens from the filter button of Records.
/// It closes with the new RecordFilter, or null if the user changes nothing.
class RecordFilterSheet extends StatefulWidget {
  const RecordFilterSheet({super.key, required this.filter});

  final RecordFilter filter;

  @override
  State<RecordFilterSheet> createState() => _RecordFilterSheetState();
}

class _RecordFilterSheetState extends State<RecordFilterSheet> {
  late String _category = widget.filter.category;
  late String _account = widget.filter.account;
  late String _currency = widget.filter.currency;

  void _apply() {
    Navigator.pop(
      context,
      RecordFilter(category: _category, account: _account, currency: _currency),
    );
  }

  @override
  Widget build(BuildContext context) {
    // "Other" is an expense and an income category, a map keeps it only once
    final Map<String, String> categoryNames = {'': 'All'};
    final Map<String, IconData> categoryIcons = {};
    for (final category in categories) {
      categoryNames[category.name] = category.name;
      categoryIcons[category.name] = category.icon;
    }

    final Map<String, String> accountNames = {'': 'All'};
    for (final account in accountService.getAll()) {
      accountNames[account.name] = account.name;
    }

    final Map<String, String> currencyNames = {'': 'All'};
    for (final currency in Currency.values) {
      final String code = currency.name.toUpperCase(); // USD or KHR
      currencyNames[code] = code;
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const FieldLabel('Category'),
            DropdownBox<String>(
              value: _category,
              options: categoryNames,
              icons: categoryIcons,
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 16),
            const FieldLabel('Account'),
            DropdownBox<String>(
              value: _account,
              options: accountNames,
              onChanged: (value) => setState(() => _account = value!),
            ),
            const SizedBox(height: 16),
            const FieldLabel('Currency'),
            DropdownBox<String>(
              value: _currency,
              options: currencyNames,
              onChanged: (value) => setState(() => _currency = value!),
            ),
            const SizedBox(height: 24),
            ButtonPair(
              leftLabel: 'Clear',
              onLeft: () => Navigator.pop(context, const RecordFilter()),
              rightLabel: 'Apply',
              onRight: _apply,
            ),
          ],
        ),
      ),
    );
  }
}
