import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/month_selector.dart';
import '../Homes/widget/home_navigation.dart';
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
                  Expanded(child: _buildFilterButton(filter)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              child: RecordList(month: _month, filter: _filter),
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

  // Same look as the Expense / Income / Transfer buttons of Add Record
  Widget _buildFilterButton(String filter) {
    final bool isSelected = _filter == filter;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            _filter = filter;
          });
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: isSelected ? Colors.white : AppColors.textPrimary,
          backgroundColor: isSelected ? AppColors.navy : AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          filter,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
