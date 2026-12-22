import 'account_service.dart';
import 'record_service.dart';
import 'storage_service.dart';

// One storage for the whole app, so every screen sees the same data.
// shortcut: kept in memory only, accounts and records are lost when the app closes.
// Save them on the device when all screens work.
final StorageService storage = StorageService();
final AccountService accountService = AccountService(storage);
final RecordService recordService = RecordService(storage);
