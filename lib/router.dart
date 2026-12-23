import 'package:go_router/go_router.dart';

import 'ui/screens/Welcome/welcome_screen.dart';
import 'ui/screens/Homes/home_screen.dart';
import 'ui/screens/Records/record_screen.dart';
import 'ui/screens/Records/edit_record_screen.dart';
import 'ui/screens/Records/add_record_screen.dart';
import 'ui/screens/Settings/settings_screen.dart';
import 'ui/screens/Settings/edit_profile_screen.dart';
import 'ui/screens/Accounts/account_screen.dart';
import 'ui/screens/Accounts/account_form_screen.dart';
import 'ui/screens/Challenges/challenge_screen.dart';
import 'ui/screens/Challenges/challenge_form_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (c, s) => const WelcomeScreen()),
    GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
    GoRoute(path: '/add-record', builder: (c, s) => const AddRecordScreen()),
    GoRoute(path: '/records', builder: (c, s) => const RecordScreen()),
    GoRoute(
      path: '/edit-record/:accountId/:recordId',
      builder: (c, s) => EditRecordScreen(
        accountId: s.pathParameters['accountId']!,
        recordId: s.pathParameters['recordId']!,
      ),
    ),
    GoRoute(path: '/challenges', builder: (c, s) => const ChallengeScreen()),
    GoRoute(
      path: '/create-challenge',
      builder: (c, s) => const ChallengeFormScreen(),
    ),
    GoRoute(
      path: '/edit-challenge/:id',
      builder: (c, s) =>
          ChallengeFormScreen(challengeId: s.pathParameters['id']),
    ),
    GoRoute(
      path: '/edit-goal/:id',
      builder: (c, s) => ChallengeFormScreen(goalId: s.pathParameters['id']),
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
  ],
);
