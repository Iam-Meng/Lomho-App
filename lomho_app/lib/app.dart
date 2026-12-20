import 'package:flutter/material.dart';

import 'router.dart';

class LomhoApp extends StatelessWidget {
  const LomhoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
