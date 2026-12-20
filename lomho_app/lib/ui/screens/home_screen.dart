import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../service/setting_service.dart';

// TODO: Create Home Dashboard with the following features:
// 1. Display a welcome message with the user's name.
// 2. Show Total Balance and Account
// 3. Show filter + arrow
// 4. Show a list of recent transactions with the following details:
//    - Category (with icon)
//    - Description
//    - Date
//    - Amount
// 5. Show a short challenge if has
// 6. Show a saving goal if has
// 7. Footer with navigation:
//   - Home
//   - Analytics
//   - Add Button
//   - Records
//   - Challenge
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _name = '';
  String _initials = '';
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    SettingsService().loadFullName().then((name) {
      if (mounted) {
        setState(() {
          _name = name ?? '';
          _initials = _buildInitials(_name);
        });
      }
    });
  }

  String _buildInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '';
    final firstInitial = parts.first[0].toUpperCase();
    final lastInitial = parts.length > 1 ? parts.last[0].toUpperCase() : '';
    return '$firstInitial$lastInitial';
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
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            icon: Icon(
              _isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 24,
            ),
            style: IconButton.styleFrom(
              side: const BorderSide(color: Colors.black, width: 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            tooltip: _isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: () {},
          ),
          SizedBox(width: 8),
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            icon: const Icon(Icons.settings_outlined, size: 24),
            tooltip: 'Settings',
            style: IconButton.styleFrom(
              side: const BorderSide(color: Colors.black, width: 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20.0),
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
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF14181F),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _name.isEmpty ? 'Hello!' : 'Hello, $_name!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF14181F),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 200,
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Balance',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF14181F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$0.00',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF14181F),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
