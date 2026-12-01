// import 'package:flutter/material.dart';

// import '../../../model/account.dart';
// import '../../../model/challenge.dart';
// import '../../../model/money_record.dart';
// import '../../../model/user_settings.dart';
// import '../../theme/theme_controller.dart';
// import '../../widgets/challenge_card.dart';
// import '../../widgets/record_tile.dart';
// import '../report/report_screen.dart';
// import '../settings/settings_screen.dart';
// import 'home_summary.dart';
// import 'widgets/balance_card.dart';
// import 'widgets/home_header.dart';
// import 'widgets/month_summary.dart';
// import 'widgets/spending_breakdown.dart';

// /// Stateful because it owns two things that change while the screen is open:
// ///  - _hidden: are the amounts hidden? (eye button)
// ///  - _month:  which month are we looking at? (< > buttons)
// /// Everything else is passed in, so this screen needs no service yet.
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({
//     super.key,
//     required this.settings,
//     required this.accounts,
//     required this.records,
//     required this.challenges,
//     required this.onAddRecord,
//     required this.onSeeRecords,
//     required this.onSeeChallenges,
//   });

//   final UserSettings settings;
//   final List<Account> accounts;
//   final List<MoneyRecord> records;
//   final List<Challenge> challenges;

//   // The tab bar owns navigation, so Home just asks it to go.
//   final VoidCallback onAddRecord;
//   final VoidCallback onSeeRecords;
//   final VoidCallback onSeeChallenges;

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   bool _hidden = false;
//   late DateTime _month;

//   @override
//   void initState() {
//     super.initState();
//     final now = DateTime.now();
//     _month = DateTime(now.year, now.month);
//   }

//   bool get _isCurrentMonth {
//     final now = DateTime.now();
//     return _month.year == now.year && _month.month == now.month;
//   }

//   void _changeMonth(int delta) {
//     setState(() {
//       _month = DateTime(_month.year, _month.month + delta);
//     });
//   }

//   void _openSettings() {
//     Navigator.of(context)
//         .push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
//   }

//   void _openReport() {
//     Navigator.of(context)
//         .push(MaterialPageRoute(builder: (_) => const ReportScreen()));
//   }

//   @override
//   Widget build(BuildContext context) {
//     final s = widget.settings;
//     final bool isDark = Theme.of(context).brightness == Brightness.dark;
//     final bool isEmpty = widget.records.isEmpty;

//     final summary = HomeSummary.from(
//       accounts: widget.accounts,
//       records: widget.records,
//       currency: s.defaultCurrency,
//       rate: s.exchangeRate,
//       month: _month,
//     );
//     final running = widget.challenges.where((c) => c.isRunning()).toList();

//     return Scaffold(
//       body: SafeArea(
//         child: ListView(
//           padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
//           children: [
//             HomeHeader(
//               greeting: s.greeting(),
//               date: DateTime.now(),
//               isDark: isDark,
//               onThemeTap: toggleThemeMode,
//               onSettingsTap: _openSettings,
//             ),
//             const SizedBox(height: 18),
//             BalanceCard(
//               total: summary.totalBalance,
//               totalOther: summary.totalBalanceOther,
//               accountCount: widget.accounts.length,
//               usdHeld: summary.usdHeld,
//               rielHeld: summary.rielHeld,
//               hidden: _hidden,
//               onToggleHidden: () => setState(() => _hidden = !_hidden),
//             ),
//             const SizedBox(height: 18),

//             if (isEmpty)
//               _EmptyHome(onAddRecord: widget.onAddRecord)
//             else ...[
//               MonthSummary(
//                 month: _month,
//                 moneyIn: summary.moneyIn,
//                 moneyOut: summary.moneyOut,
//                 hidden: _hidden,
//                 onPrevious: () => _changeMonth(-1),
//                 onNext: _isCurrentMonth ? null : () => _changeMonth(1),
//               ),
//               const SizedBox(height: 18),
//               SpendingBreakdown(
//                 spending: summary.spending,
//                 hidden: _hidden,
//                 onSeeReport: _openReport,
//               ),
//               if (running.isNotEmpty) ...[
//                 const SizedBox(height: 18),
//                 _SectionHeader(
//                   title: 'Your challenges',
//                   action: 'See all',
//                   onAction: widget.onSeeChallenges,
//                 ),
//                 const SizedBox(height: 6),
//                 SizedBox(
//                   height: 138,
//                   child: ListView.separated(
//                     scrollDirection: Axis.horizontal,
//                     itemCount: running.length,
//                     separatorBuilder: (_, _) => const SizedBox(width: 12),
//                     itemBuilder: (context, i) {
//                       final c = running[i];
//                       return ChallengeCard(
//                         challenge: c,
//                         spent: c.spent(widget.records),
//                         hidden: _hidden,
//                         onTap: widget.onSeeChallenges,
//                       );
//                     },
//                   ),
//                 ),
//               ],
//               const SizedBox(height: 18),
//               _SectionHeader(
//                 title: 'Recent',
//                 action: 'See all',
//                 onAction: widget.onSeeRecords,
//               ),
//               const SizedBox(height: 6),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 4,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).colorScheme.surface,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Column(
//                   children: [
//                     for (int i = 0; i < summary.recent.length; i++) ...[
//                       if (i > 0)
//                         Divider(
//                           height: 1,
//                           color: Theme.of(context).colorScheme.outline,
//                         ),
//                       RecordTile(record: summary.recent[i], hidden: _hidden),
//                     ],
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

// /// Small private widgets used only here stay in this file.
// class _SectionHeader extends StatelessWidget {
//   const _SectionHeader({
//     required this.title,
//     required this.action,
//     required this.onAction,
//   });

//   final String title;
//   final String action;
//   final VoidCallback onAction;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
//         ),
//         TextButton(
//           onPressed: onAction,
//           style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
//           child: Text(action),
//         ),
//       ],
//     );
//   }
// }

// /// First-run Home: no chart, no fake numbers, one clear action.
// class _EmptyHome extends StatelessWidget {
//   const _EmptyHome({required this.onAddRecord});

//   final VoidCallback onAddRecord;

//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: scheme.surface,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Column(
//         children: [
//           Icon(
//             Icons.receipt_long_outlined,
//             size: 36,
//             color: scheme.onSurfaceVariant,
//           ),
//           const SizedBox(height: 10),
//           const Text(
//             'No records yet',
//             style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             'Add your first record and your balance and spending will show up here.',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: 13,
//               color: scheme.onSurfaceVariant,
//               height: 1.4,
//             ),
//           ),
//           const SizedBox(height: 16),
//           SizedBox(
//             width: double.infinity,
//             height: 52,
//             child: FilledButton.icon(
//               onPressed: onAddRecord,
//               style: FilledButton.styleFrom(shape: const StadiumBorder()),
//               icon: const Icon(Icons.add),
//               label: const Text('Add your first record'),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
