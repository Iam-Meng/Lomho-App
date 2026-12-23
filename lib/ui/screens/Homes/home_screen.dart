import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../model/currency.dart';
import '../../../service/setting_service.dart';
import '../../widgets/logo_title.dart';
import '../Records/widget/month_filter_row.dart';
import '../Records/widget/record_filter_sheet.dart';
import '../Records/widget/record_list.dart';
import 'widget/balance_box.dart';
import 'widget/greeting_box.dart';
import 'widget/home_navigation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _name = '';
  bool _isDarkMode = false;
  bool _isUSD = true;
  bool _isBalanceVisible = true;
  // The month shown between the < and > buttons.
  DateTime _month = DateTime.now();

  // The filter the user chose for the records list.
  RecordFilter _filter = const RecordFilter();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // Reads the saved name and default currency.
  Future<void> _loadSettings() async {
    final name = await SettingsService().loadFullName();
    final currency = await SettingsService().loadCurrency();
    if (!mounted) return;
    setState(() {
      _name = name ?? '';
      _isUSD = currency == Currency.usd;
    });
  }

  // Opens Settings, then loads again because the user may have changed something.
  Future<void> _openSettings() async {
    await context.push('/settings');
    if (!mounted) return;
    _loadSettings();
  }

  Future<void> _openRecord(String accountId, String recordId) async {
    await context.push('/edit-record/$accountId/$recordId');
    if (!mounted) return;
    setState(() {});
  }

  // One of the square buttons at the top right
  Widget _buildTopButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      icon: Icon(icon, size: 24),
      tooltip: tooltip,
      style: IconButton.styleFrom(
        // no extra space, so the icon sits in the center
        padding: EdgeInsets.zero,
        side: const BorderSide(color: Colors.black, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LogoTitle(),
        actions: [
          _buildTopButton(
            icon: _isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: _isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
          ),
          SizedBox(width: 8),
          _buildTopButton(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
          const SizedBox(
            width: 16,
          ), // same as the left gap (AppBar titleSpacing = 16)
        ],
      ),

      /// Body Section
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: GreetingBox(name: _name),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: BalanceBox(
                totalCurrency: _isUSD ? Currency.usd : Currency.khr,
                isVisible: _isBalanceVisible,
                onVisibleTap: () {
                  setState(() {
                    _isBalanceVisible = !_isBalanceVisible;
                  });
                },
                onCurrencyTap: () {
                  setState(() {
                    _isUSD = !_isUSD;
                  });
                },
              ),
            ),

            /// Filter Section
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: MonthFilterRow(
                month: _month,
                onMonthChanged: (month) => setState(() => _month = month),
                filter: _filter,
                onFilterChanged: (filter) => setState(() => _filter = filter),
              ),
            ),

            RecordList(
              month: _month,
              filter: _filter,
              onRecordTap: _openRecord,
            ),
          ],
        ),
      ),
      bottomNavigationBar: HomeNavigation(
        selectedIndex: 0,
        onRecordAdded: () => setState(() {}),
      ),
    );
  }
}
