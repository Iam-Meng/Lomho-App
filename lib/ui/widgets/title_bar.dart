import 'package:flutter/material.dart';

/// The bar at the top of a screen, with the title in the middle.
AppBar titleBar(String title, {List<Widget>? actions}) {
  return AppBar(
    centerTitle: true,
    title: Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    ),
    actions: actions,
  );
}
