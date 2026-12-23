import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../model/currency.dart';
import '../../../model/record_filter.dart';
import '../../../service/setting_service.dart';
import '../../widgets/home_navigation.dart';
import '../../widgets/tab_button.dart';
import '../../widgets/title_bar.dart';
import 'widget/month_filter_row.dart';
import 'widget/month_summary.dart';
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
      appBar: titleBar('Records'),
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
            child: TypeTabs(
              selected: _filter.type,
              onChanged: (type) =>
                  setState(() => _filter = _filter.withType(type)),
            ),
          ),
          const SizedBox(height: 12),
          MonthSummary(
            month: _month,
            filter: _filter,
            defaultCurrency: _summaryCurrency,
          ),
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
}
