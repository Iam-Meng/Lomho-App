// import 'package:flutter/material.dart';

// import '../../../../utils/money_format.dart';
// import '../../../theme/category_style.dart';
// import '../home_summary.dart';

// /// "Where it went": one segmented bar + a legend. Stateless.
// class SpendingBreakdown extends StatelessWidget {
//   const SpendingBreakdown({
//     super.key,
//     required this.spending,
//     required this.hidden,
//     required this.onSeeReport,
//   });

//   final List<CategorySpend> spending;
//   final bool hidden;
//   final VoidCallback onSeeReport;

//   Color _colorOf(CategorySpend s) => CategoryStyle.of(s.category?.id).color;

//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: scheme.surface,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text('Where it went', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
//               TextButton(
//                 onPressed: onSeeReport,
//                 style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
//                 child: const Text('See report'),
//               ),
//             ],
//           ),
//           if (spending.isEmpty)
//             Padding(
//               padding: const EdgeInsets.only(bottom: 4),
//               child: Text(
//                 'No spending this month.',
//                 style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
//               ),
//             )
//           else ...[
//             SizedBox(
//               height: 16,
//               child: Row(
//                 children: [
//                   for (int i = 0; i < spending.length; i++) ...[
//                     if (i > 0) const SizedBox(width: 3),
//                     Expanded(
//                       // flex must be an int: the amount in cents/riels works.
//                       flex: spending[i].money.amount <= 0 ? 1 : spending[i].money.amount,
//                       child: Container(
//                         decoration: BoxDecoration(
//                           color: _colorOf(spending[i]),
//                           borderRadius: BorderRadius.horizontal(
//                             left: Radius.circular(i == 0 ? 8 : 3),
//                             right: Radius.circular(i == spending.length - 1 ? 8 : 3),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             const SizedBox(height: 14),
//             Wrap(
//               runSpacing: 8,
//               children: [
//                 for (final CategorySpend s in spending)
//                   FractionallySizedBox(
//                     widthFactor: 0.5,
//                     child: Padding(
//                       padding: const EdgeInsets.only(right: 12),
//                       child: Row(
//                         children: [
//                           Container(
//                             width: 10,
//                             height: 10,
//                             decoration: BoxDecoration(
//                               color: _colorOf(s),
//                               borderRadius: BorderRadius.circular(3),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(s.label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
//                           ),
//                           Text(
//                             hidden ? hiddenAmount : formatMoney(s.money),
//                             style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }
