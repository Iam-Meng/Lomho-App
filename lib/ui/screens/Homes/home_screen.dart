import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../../service/setting_service.dart';
import '../../widgets/month_selector.dart';
import '../Records/widget/record_list.dart';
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

  // The filter the user chose for the records list.
  String _filter = 'All';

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

  // Same style for every balance: USD: 5.00 $ or KHR: 1,000 ៛
  String _formatBalance(Currency currency, int amount) {
    final String code = currency.name.toUpperCase(); // USD or KHR
    return '$code: ${currency.formatNumber(amount)} ${currency.symbol}';
  }

  // The balance of the default account, or 0 when there is none.
  int _defaultBalance(Currency currency) {
    for (final account in accountService.getAll()) {
      if (account.isDefault) return account.balanceOf(currency);
    }
    return 0;
  }

  String _balanceText(String value) {
    return _isBalanceVisible ? value : '••••';
  }

  @override
  Widget build(BuildContext context) {
    final Currency totalCurrency = _isUSD ? Currency.usd : Currency.khr;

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
                              // All accounts together, without saving accounts
                              _balanceText(
                                _formatBalance(
                                  totalCurrency,
                                  accountService.getTotalBalance(totalCurrency),
                                ),
                              ),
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
                    // Goes to a second line when the amounts are long
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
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
                            _balanceText(
                              _formatBalance(
                                Currency.usd,
                                _defaultBalance(Currency.usd),
                              ),
                            ),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF14181F),
                            ),
                          ),
                        ),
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
                            _balanceText(
                              _formatBalance(
                                Currency.khr,
                                _defaultBalance(Currency.khr),
                              ),
                            ),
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
                    Expanded(
                      child: MonthSelector(
                        month: _month,
                        onChanged: (month) {
                          setState(() {
                            _month = month;
                          });
                        },
                      ),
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
                      ],
                    ),
                  ],
                ),
              ),
            ),

            RecordList(month: _month, filter: _filter),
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
