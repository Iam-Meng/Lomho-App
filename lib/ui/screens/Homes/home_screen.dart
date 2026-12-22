import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../model/currency.dart';
import '../../../service/setting_service.dart';
import 'widget/home_navigation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _name = '';
  String _initials = '';
  bool _isDarkMode = false;
  bool _isUSD = true;
  bool _isBalanceVisible = true;
  // The month shown between the < and > buttons.
  DateTime _month = DateTime.now();

  // The filter the user chose. TODO: use it on the records list later.
  String _filter = 'All';

  void _previousMonth() {
    setState(() {
      _month = DateTime(_month.year, _month.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _month = DateTime(_month.year, _month.month + 1);
    });
  }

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
      _initials = _buildInitials(_name);
      _isUSD = currency == Currency.usd;
    });
  }

  // Opens Settings, then loads again because the user may have changed something.
  Future<void> _openSettings() async {
    await context.push('/settings');
    if (!mounted) return;
    _loadSettings();
  }

  String _buildInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '';
    final firstInitial = parts.first[0].toUpperCase();
    final lastInitial = parts.length > 1 ? parts.last[0].toUpperCase() : '';
    return '$firstInitial$lastInitial';
  }

  String _balanceText(String value) {
    return _isBalanceVisible ? value : '••••';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/Lomho_Logo.webp',
                height: 32,
                width: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "LOMHO",
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14181F),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            icon: Icon(
              _isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 24,
            ),
            style: IconButton.styleFrom(
              padding: EdgeInsets
                  .zero, // no extra space, so the icon sits in the center
              side: const BorderSide(color: Colors.black, width: 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            tooltip: _isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
          ),
          SizedBox(width: 8),
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            icon: const Icon(Icons.settings_outlined, size: 24),
            tooltip: 'Settings',
            style: IconButton.styleFrom(
              padding: EdgeInsets
                  .zero, // no extra space, so the icon sits in the center
              side: const BorderSide(color: Colors.black, width: 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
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
            /// Greeting Section (same box style as Balance)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.black, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                        shape: BoxShape.rectangle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _initials,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF14181F),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _name.isEmpty ? 'Hello!' : 'Hello, $_name!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF14181F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// Balance Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Total Balance ',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF14181F),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          // Makes a long amount smaller, so it stays on one line
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              // TODO: Shows the total balance of sum account (exclude saving accounts) in USD or KHR depending on _isUSD
                              // TODO: Replace with actual total balance value
                              _balanceText(_isUSD ? 'USD: 0.00 \$' : 'KHR: 0 ៛'),
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF14181F),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _isBalanceVisible
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          tooltip: _isBalanceVisible
                              ? 'Hide balance'
                              : 'Show balance',
                          onPressed: () {
                            setState(() {
                              _isBalanceVisible = !_isBalanceVisible;
                            });
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.swap_horiz_outlined),
                          tooltip: 'KHR/USD',
                          onPressed: () {
                            setState(() {
                              _isUSD = !_isUSD;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            border: Border.all(
                              color: const Color(0xFFE4E6EE),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            // USD currency value of default account
                            // TODO: Replace with actual currency value
                            _balanceText('USD: 0.00 \$'),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF14181F),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            border: Border.all(
                              color: const Color(0xFFE4E6EE),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            // KHR currency value of default account
                            // TODO: Replace with actual currency value
                            _balanceText('KHR: 0 ៛'),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF14181F),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            /// Filter Section
            Container(
              padding: const EdgeInsets.all(20.0),
              child: Center(
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_outlined),
                      tooltip: 'Previous',
                      onPressed: _previousMonth,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          border: Border.all(
                            color: const Color(0xFFE4E6EE),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            // Shows the month like "December 2026"
                            DateFormat('MMMM yyyy').format(_month),
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF14181F),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_outlined),
                      tooltip: 'Next',
                      onPressed: _nextMonth,
                    ),
                    // Filter button: shows a small menu when tapped
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.filter_list),
                      tooltip: 'Filter',
                      initialValue: _filter, // highlights the current choice
                      onSelected: (value) {
                        setState(() {
                          _filter = value;
                        });
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'All', child: Text('All')),
                        PopupMenuItem(value: 'Expense', child: Text('Expense')),
                        PopupMenuItem(value: 'Income', child: Text('Income')),
                        PopupMenuItem(
                          value: 'Transfer',
                          child: Text('Transfer'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // TODO: After finishing account, challenge, records screen
            /// SingleChildScrollView:
            ///  Short Challenge Section
            ///  Short Saving Goal Section
            ///  Recent Records Section
          ],
        ),
      ),
      bottomNavigationBar: const HomeNavigation(selectedIndex: 0),
    );
  }
}
