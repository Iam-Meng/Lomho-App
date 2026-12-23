import 'account_service.dart';
import 'category_service.dart';
import 'challenge_service.dart';
import 'goal_service.dart';
import 'record_service.dart';
import 'storage_service.dart';

// One storage for the whole app, so every screen sees the same data.
// main.dart loads it when the app starts, the services save it after each change.
final StorageService storage = StorageService();
final AccountService accountService = AccountService(storage);
final CategoryService categoryService = CategoryService(storage);
final RecordService recordService = RecordService(
  storage,
  accountService: accountService,
);
final GoalService goalService = GoalService(storage, accountService);
final ChallengeService challengeService = ChallengeService(
  storage,
  accountService,
);
