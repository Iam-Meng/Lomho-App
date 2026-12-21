import 'package:go_router/go_router.dart';

import 'ui/screens/welcome_screen.dart';
import 'ui/screens/Homes/home_screen.dart';
import 'ui/screens/Records/record_screen.dart';
import 'ui/screens/Records/widget/add_record.dart';
import 'ui/screens/navigation_placeholder_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (c, s) => const WelcomeScreen()),
    GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
    GoRoute(
      path: '/analysis',
      builder: (c, s) => const NavigationPlaceholderScreen(
        title: 'Analysis',
        selectedIndex: 1,
      ),
    ),
    GoRoute(path: '/add-record', builder: (c, s) => const AddRecord()),
    GoRoute(path: '/records', builder: (c, s) => const RecordScreen()),
    GoRoute(
      path: '/challenge',
      builder: (c, s) => const NavigationPlaceholderScreen(
        title: 'Challenge',
        selectedIndex: 4,
      ),
    ),
  ],
);
