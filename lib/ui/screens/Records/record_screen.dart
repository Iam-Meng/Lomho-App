import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../model/category.dart';
import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../../service/setting_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/tab_button.dart';
import '../Homes/widget/home_navigation.dart';
import 'widget/month_filter_row.dart';
import 'widget/record_filter_sheet.dart';
import 'widget/record_list.dart';

/// The history of all expenses and incomes, one month at a time.
class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  DateTime _month = DateTime.now();
  RecordFilter _filter = const RecordFilter();
  Currency _summaryCurrency = Currency.usd;

  @override
  void initState() {
    super.initState();
    _loadSummaryCurrency();
  }

  Future<void> _loadSummaryCurrency() async {
    final currency = await SettingsService().loadCurrency();
    if (!mounted) return;
    setState(() {
      _summaryCurrency = currency;
    });
  }

  Future<void> _openRecord(String accountId, String recordId) async {
    await context.push('/edit-record/$accountId/$recordId');
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Records',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: MonthFilterRow(
              month: _month,
              onMonthChanged: (month) => setState(() => _month = month),
              filter: _filter,
              onFilterChanged: (filter) => setState(() => _filter = filter),
              hasTabs: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: Row(
              children: [
                for (final type in const ['', 'Expense', 'Income'])
                  Expanded(
                    child: TabButton(
                      label: type == '' ? 'All' : type,
                      isSelected: _filter.type == type,
                      onPressed: () {
                        setState(() {
                          _filter = _filter.withType(type);
                        });
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildMonthlySummary(),
          Expanded(
            child: SingleChildScrollView(
              child: RecordList(
                month: _month,
                filter: _filter,
                onRecordTap: _openRecord,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: HomeNavigation(
        selectedIndex: 3,
        onRecordAdded: () => setState(() {}),
      ),
    );
  }

  Widget _buildMonthlySummary() {
    final currency = _filter.currency.isEmpty
        ? _summaryCurrency
        : Currency.values.byName(_filter.currency.toLowerCase());
    var income = 0;
    var expense = 0;

    for (final account in accountService.getAll()) {
      for (final record in recordService.getRecordsByMonth(
        account.id,
        _month.year,
        _month.month,
      )) {
        if (!_filter.matches(record, account)) continue;
        final amount = accountService.convert(
          record.amount,
          record.currency,
          currency,
        );
        if (record.type == RecordType.income) {
          income += amount;
        } else {
          expense += amount;
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Row(
        children: [
          Expanded(child: _summaryItem('Expense', currency.format(expense))),
          const SizedBox(width: 8),
          Expanded(child: _summaryItem('Income', currency.format(income))),
          const SizedBox(width: 8),
          Expanded(
            child: _summaryItem(
              'Total',
              _formatAmount(currency, income - expense),
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(Currency currency, int amount) {
    if (amount < 0) return '-${currency.format(-amount)}';
    return currency.format(amount);
  }

  Widget _summaryItem(String label, String amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
