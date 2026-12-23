import 'package:flutter/material.dart';

import '../../../../model/record_filter.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/month_selector.dart';
import 'record_filter_sheet.dart';

/// The month and the filter button on one line, used by Home and Records.
/// The chosen filter is shown below them.
class MonthFilterRow extends StatelessWidget {
  const MonthFilterRow({
    super.key,
    required this.month,
    required this.onMonthChanged,
    required this.filter,
    required this.onFilterChanged,
    this.hasTabs = false,
  });

  final DateTime month;
  final ValueChanged<DateTime> onMonthChanged;
  final RecordFilter filter;
  final ValueChanged<RecordFilter> onFilterChanged;
  final bool hasTabs; // the screen has its own All / Expense / Income tabs

  Future<void> _openFilter(BuildContext context) async {
    final RecordFilter? chosen = await showModalBottomSheet<RecordFilter>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true, // the panel is as tall as its content
      backgroundColor: AppColors.surface,
      builder: (context) =>
          RecordFilterSheet(filter: filter, showType: !hasTabs),
    );
    if (chosen != null) onFilterChanged(chosen); // null: closed, no change
  }

  @override
  Widget build(BuildContext context) {
    // The tabs already show the type
    final String text = hasTabs ? filter.withType('').text : filter.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: MonthSelector(month: month, onChanged: onMonthChanged),
            ),
            IconButton(
              onPressed: () => _openFilter(context),
              tooltip: 'Filter',
              icon: const Icon(Icons.filter_list),
            ),
          ],
        ),
        if (text != '')
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
