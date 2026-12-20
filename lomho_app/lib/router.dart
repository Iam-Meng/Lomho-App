import 'package:go_router/go_router.dart';

import 'ui/screens/welcome_screen.dart';
import 'ui/screens/home_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (c, s) => const WelcomeScreen()),
    GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
  ],
);
