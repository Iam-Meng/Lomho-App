enum RecordType { income, expense }

class Category {
  final String id;
  final String name;
  final RecordType type;

  const Category({required this.id, required this.name, required this.type});
}

// The fixed list of categories the user can choose from.
const List<Category> categories = [
  Category(id: 'food', name: 'Food', type: RecordType.expense),
  Category(id: 'transport', name: 'Transport', type: RecordType.expense),
  Category(id: 'study', name: 'Study', type: RecordType.expense),
  Category(id: 'shopping', name: 'Shopping', type: RecordType.expense),
  Category(id: 'bills', name: 'Bills', type: RecordType.expense),
  Category(id: 'other-expense', name: 'Other', type: RecordType.expense),
  Category(id: 'allowance', name: 'Allowance', type: RecordType.income),
  Category(id: 'salary', name: 'Salary', type: RecordType.income),
  Category(id: 'gift', name: 'Gift', type: RecordType.income),
  Category(id: 'other-income', name: 'Other', type: RecordType.income),
];
