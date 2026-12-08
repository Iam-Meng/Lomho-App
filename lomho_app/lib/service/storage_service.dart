import '../model/account.dart';

class StorageService {
  final List<Account> accounts = [];
  int _counter = 0;

  String nextId() => '${++_counter}';

  Account getAccount(String id) => accounts.firstWhere(
    (account) => account.id == id,
    orElse: () => throw ArgumentError('Account not found: $id'),
  );
}
