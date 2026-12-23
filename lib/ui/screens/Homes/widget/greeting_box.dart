import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The first box of Home: the initials and "Hello, name!".
class GreetingBox extends StatelessWidget {
  const GreetingBox({super.key, required this.name});

  final String name; // the full name, empty when none is saved

  String _buildInitials() {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '';
    final firstInitial = parts.first.characters.first.toUpperCase();
    final lastInitial = parts.length > 1
        ? parts.last.characters.first.toUpperCase()
        : '';
    return '$firstInitial$lastInitial';
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle style = GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: const Color(0xFF14181F),
    );

    return Container(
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
            child: Text(_buildInitials(), style: style),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name.isEmpty ? 'Hello!' : 'Hello, $name!',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
