import 'package:go_router/go_router.dart';

import 'ui/screens/welcome_screen.dart';
import 'ui/screens/Homes/home_screen.dart';
import 'ui/screens/Records/record_screen.dart';
import 'ui/screens/Records/widget/add_record.dart';
import 'ui/screens/Settings/settings_screen.dart';
import 'ui/screens/Settings/edit_profile_screen.dart';
import 'ui/screens/Accounts/account_screen.dart';
import 'ui/screens/Accounts/account_form_screen.dart';
import 'ui/screens/Accounts/transfer_screen.dart';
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
    GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
    GoRoute(
      path: '/edit-profile',
      builder: (c, s) => const EditProfileScreen(),
    ),
    GoRoute(path: '/accounts', builder: (c, s) => const AccountScreen()),
    GoRoute(
      path: '/create-account',
      builder: (c, s) => const AccountFormScreen(),
    ),
    GoRoute(
      path: '/edit-account/:id',
      builder: (c, s) => AccountFormScreen(accountId: s.pathParameters['id']),
    ),
    GoRoute(path: '/transfer', builder: (c, s) => const TransferScreen()),
    // TODO: Replace with the real screen when it is built
    GoRoute(
      path: '/add-category',
      builder: (c, s) => const NavigationPlaceholderScreen(
        title: 'Add New Category',
        selectedIndex: 0,
      ),
    ),
  ],
);
