import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The logo and LOMHO at the top of the Welcome screen and Home.
class LogoTitle extends StatelessWidget {
  const LogoTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}
