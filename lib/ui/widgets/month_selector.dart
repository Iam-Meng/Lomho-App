import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

/// The month with month-by-month arrows and a year picker. Used by Home and Records.
class MonthSelector extends StatelessWidget {
  const MonthSelector({
    super.key,
    required this.month,
    required this.onChanged,
  });

  final DateTime month;
  final ValueChanged<DateTime> onChanged; // gives back the new month

  Future<void> _selectYear(BuildContext context) async {
    final year = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select year'),
        content: SizedBox(
          width: 280,
          height: 320,
          child: YearPicker(
            firstDate: DateTime(month.year < 2020 ? month.year : 2020),
            lastDate: DateTime(month.year > 2030 ? month.year : 2030),
            selectedDate: month,
            onChanged: (selected) => Navigator.pop(context, selected.year),
          ),
        ),
      ),
    );
    if (year != null) onChanged(DateTime(year, month.month));
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left_outlined),
          tooltip: 'Previous',
          onPressed: () => onChanged(DateTime(month.year, month.month - 1)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: InkWell(
            onTap: () => _selectYear(context),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                border: Border.all(color: const Color(0xFFE4E6EE), width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  DateFormat('MMMM yyyy').format(month),
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF14181F),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.chevron_right_outlined),
          tooltip: 'Next',
          onPressed: () => onChanged(DateTime(month.year, month.month + 1)),
        ),
      ],
    );
  }
}
