import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../widgets/month_selector.dart';
import '../../widgets/tab_button.dart';
import '../Homes/widget/home_navigation.dart';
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
  String _filter = 'All';
  RecordFilter _moreFilter = const RecordFilter();

  Future<void> _openFilter() async {
    final RecordFilter? chosen = await showModalBottomSheet<RecordFilter>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true, // the panel is as tall as its content
      backgroundColor: AppColors.surface,
      builder: (context) => RecordFilterSheet(filter: _moreFilter),
    );
    if (chosen == null) return; // closed without Apply or Clear
    setState(() {
      _moreFilter = chosen;
    });
  }

  Future<void> _openRecord(String accountId, String recordId) async {
    await context.push('/edit-record/$accountId/$recordId');
    if (!mounted) return;
    setState(() {});
  }

  // For example: Food, Cash, USD
  String _filterText() {
    final List<String> chosen = [];
    if (_moreFilter.category != '') chosen.add(_moreFilter.category);
    if (_moreFilter.account != '') chosen.add(_moreFilter.account);
    if (_moreFilter.currency != '') chosen.add(_moreFilter.currency);
    if (chosen.isEmpty) return 'All records';
    return chosen.join(', ');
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
            child: MonthSelector(
              month: _month,
              onChanged: (month) {
                setState(() {
                  _month = month;
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: Row(
              children: [
                for (final filter in const ['All', 'Expense', 'Income'])
                  Expanded(
                    child: TabButton(
                      label: filter,
                      isSelected: _filter == filter,
                      onPressed: () {
                        setState(() {
                          _filter = filter;
                        });
                      },
                    ),
                  ),
              ],
            ),
          ),
          _buildFilterRow(),
          Expanded(
            child: SingleChildScrollView(
              child: RecordList(
                month: _month,
                filter: _filter,
                moreFilter: _moreFilter,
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

  // What is shown now, and the button that opens the filter panel
  Widget _buildFilterRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _filterText(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: _openFilter,
            tooltip: 'Filter',
            icon: const Icon(Icons.filter_list, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
