import 'package:flutter/material.dart';

import '../../../../model/account.dart';
import '../../../../model/category.dart';
import '../../../../model/currency.dart';
import '../../../../model/record.dart';
import '../../../../service/app_services.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/button_pair.dart';
import '../../../widgets/dropdown_box.dart';
import '../../../widgets/form_style.dart';
import '../../../widgets/tab_button.dart';
import 'category_picker.dart';

/// What the user chose in the filter. An empty text means "All".
class RecordFilter {
  const RecordFilter({
    this.type = '',
    this.category = '',
    this.accountType = '',
    this.account = '',
    this.currency = '',
  });

  final String type; // Expense or Income
  final String category; // for example Food
  final String accountType; // for example Saving
  final String account; // for example ABA
  final String currency; // USD or KHR

  RecordFilter withType(String newType) => RecordFilter(
    type: newType,
    category: category,
    accountType: accountType,
    account: account,
    currency: currency,
  );

  /// For example: Food, Cash, USD
  String get text {
    final List<String> chosen = [];
    for (final choice in [type, category, accountType, account, currency]) {
      if (choice != '') chosen.add(choice);
    }
    return chosen.join(', ');
  }

  /// Checks everything but the type: the totals of Records need both types.
  bool matches(MoneyRecord record, Account from) {
    if (category != '' && record.category.name != category) return false;
    if (accountType != '' && from.type.label != accountType) return false;
    if (account != '' && from.name != account) return false;
    if (currency != '' && record.currency.name.toUpperCase() != currency) {
      return false;
    }
    return true;
  }
}

/// The panel that opens from the filter button of Home and Records.
/// It closes with the new RecordFilter, or null if the user changes nothing.
class RecordFilterSheet extends StatefulWidget {
  const RecordFilterSheet({
    super.key,
    required this.filter,
    required this.showType,
  });

  final RecordFilter filter;
  final bool showType; // false when the screen has tabs for it

  @override
  State<RecordFilterSheet> createState() => _RecordFilterSheetState();
}

class _RecordFilterSheetState extends State<RecordFilterSheet> {
  late String _type = widget.filter.type;
  late String _category = widget.filter.category;
  late String _accountType = widget.filter.accountType;
  late String _account = widget.filter.account;
  late String _currency = widget.filter.currency;

  void _apply() {
    Navigator.pop(
      context,
      RecordFilter(
        type: _type,
        category: _category,
        accountType: _accountType,
        account: _account,
        currency: _currency,
      ),
    );
  }

  // "Other" is an expense and an income category, a map keeps it only once
  Map<String, Category> _categories() => {
    for (final category in categoryService.getAll()) category.name: category,
  };

  Future<void> _openCategory() async {
    const all = Category(
      id: '',
      name: 'All',
      type: RecordType.expense, // not used, All is for both types
      icon: Icons.apps,
    );
    final Category? chosen = await showCategorySheet(
      context,
      title: 'Choose Category',
      categories: [all, ..._categories().values],
      showType: true,
    );
    if (chosen == null || !mounted) return; // closed, no change
    setState(() => _category = chosen == all ? '' : chosen.name);
  }

  // Looks like a DropdownBox, but opens the panel of Add Record
  Widget _buildCategoryBox() {
    final IconData? icon = _categories()[_category]?.icon;
    return InkWell(
      onTap: _openCategory,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        decoration: boxDecoration('Select').copyWith(
          prefixIcon: icon == null ? null : Icon(icon),
          suffixIcon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textSecondary,
          ),
        ),
        child: Text(
          _category == '' ? 'All' : _category,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> typeNames = {'': 'All'};
    for (final type in AccountType.values) {
      typeNames[type.label] = type.label;
    }

    // Only the accounts of the chosen type
    final Map<String, String> accountNames = {'': 'All'};
    for (final account in accountService.getAll()) {
      if (_accountType != '' && account.type.label != _accountType) continue;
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
            if (widget.showType) ...[
              Row(
                children: [
                  for (final type in const ['', 'Expense', 'Income'])
                    Expanded(
                      child: TabButton(
                        label: type == '' ? 'All' : type,
                        isSelected: _type == type,
                        onPressed: () => setState(() => _type = type),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            const FieldLabel('Category'),
            _buildCategoryBox(),
            const SizedBox(height: 16),
            const FieldLabel('Account type'),
            DropdownBox<String>(
              value: _accountType,
              options: typeNames,
              onChanged: (value) => setState(() {
                _accountType = value!;
                _account = ''; // the old account may have another type
              }),
            ),
            const SizedBox(height: 16),
            const FieldLabel('Account'),
            DropdownBox<String>(
              key: ValueKey(_accountType), // a new type starts again from All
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
              onLeft: () => Navigator.pop(
                context,
                // Clear does not change the tab of Records
                RecordFilter(type: widget.showType ? '' : _type),
              ),
              rightLabel: 'Apply',
              onRight: _apply,
            ),
          ],
        ),
      ),
    );
  }
}
