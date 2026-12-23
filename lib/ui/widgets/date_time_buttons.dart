import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Records are saved with the hour and minute, but no seconds.
DateTime withoutSeconds(DateTime date) =>
    DateTime(date.year, date.month, date.day, date.hour, date.minute);

/// The date button and the time button, side by side.
/// They open the calendar and the time dialog, then give back the new value.
/// Used by Add Record and Create Challenge.
class DateTimeButtons extends StatelessWidget {
  const DateTimeButtons({
    super.key,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
  });

  final DateTime value;
  final DateTime firstDate; // the earliest day the user can pick
  final DateTime lastDate; // the latest day the user can pick
  final ValueChanged<DateTime> onChanged;

  // Opens a calendar so the user can choose a day. The time stays the same.
  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null) return; // the user pressed Cancel
    onChanged(
      DateTime(picked.year, picked.month, picked.day, value.hour, value.minute),
    );
  }

  // Opens a box where the user types the hour and minute.
  Future<void> _pickTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
      initialEntryMode: TimePickerEntryMode.inputOnly, // no clock
    );
    if (picked == null) return;
    onChanged(
      DateTime(value.year, value.month, value.day, picked.hour, picked.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Same look as the Account / Currency / Category boxes
    final ButtonStyle pickerStyle = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(44),
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary, // text color
      iconColor: AppColors.textSecondary, // icon color, same grey as the arrows
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 13),
    );

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickDate(context),
            style: pickerStyle,
            icon: const Icon(
              Icons.calendar_today,
              size: 18,
              color: Colors.black,
            ),
            label: Text(
              '${value.day}/${value.month}/${value.year}',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickTime(context),
            style: pickerStyle,
            icon: const Icon(Icons.access_time, size: 18, color: Colors.black),
            label: Text(TimeOfDay.fromDateTime(value).format(context)),
          ),
        ),
      ],
    );
  }
}
