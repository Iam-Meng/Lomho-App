import 'account_service.dart';
import 'storage_service.dart';

// One storage for the whole app, so every screen sees the same accounts.
// shortcut: kept in memory only, accounts are lost when the app closes.
// Save them on the device when records are saved too.
final StorageService storage = StorageService();
final AccountService accountService = AccountService(storage);
