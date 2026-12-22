import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../model/category.dart';
import '../../../../service/app_services.dart';
import '../../../theme/app_colors.dart';
import 'record_tile.dart';

/// The records of one month, newest first, with a title for each day.
/// Used by Home and Records. It does not scroll, the screen does.
class RecordList extends StatelessWidget {
  const RecordList({super.key, required this.month, required this.filter});

  final DateTime month;
  final String filter; // All, Expense or Income

  bool _isShown(RecordType type) {
    if (filter == 'Expense') return type == RecordType.expense;
    if (filter == 'Income') return type == RecordType.income;
    return true;
  }

  // Takes the records of every account and sorts them together.
  List<RecordTile> _buildTiles() {
    final List<RecordTile> tiles = [];
    for (final account in accountService.getAll()) {
      final records = recordService.getRecordsByMonth(
        account.id,
        month.year,
        month.month,
      );
      for (final record in records) {
        if (_isShown(record.type)) {
          tiles.add(RecordTile(record: record, accountName: account.name));
        }
      }
    }
    tiles.sort((a, b) {
      final int order = b.record.date.compareTo(a.record.date);
      if (order != 0) return order;
      // Same minute: the bigger id was added last
      return int.parse(b.record.id) - int.parse(a.record.id);
    });
    return tiles;
  }

  @override
  Widget build(BuildContext context) {
    final List<RecordTile> tiles = _buildTiles();
    if (tiles.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Text(
          'No records this month',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    final List<Widget> children = [];
    String lastDay = '';
    for (final tile in tiles) {
      final String day = DateFormat('d MMMM yyyy').format(tile.record.date);
      // A new day starts, so we add its title first
      if (day != lastDay) {
        children.add(_buildDayTitle(day));
        lastDay = day;
      }
      children.add(tile);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildDayTitle(String day) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        day,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
