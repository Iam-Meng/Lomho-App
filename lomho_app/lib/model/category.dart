/// A category for records, e.g. Food or Salary.
class Category {
  final String id;
  final String name;
  final bool isIncome; // true = income category (Salary), false = expense (Food)
  final bool isCustom; // true = the user created it, so it can be deleted
  final bool needsName; // true for "More" and "Other": the user types a name, example: "Haircut"

  const Category({
    required this.id,
    required this.name,
    this.isIncome = false,
    this.isCustom = false,
    this.needsName = false,
  });
}

/// Expense categories from the Add record screen.
const List<Category> expenseCategories = [
  Category(id: 'food', name: 'Food'),
  Category(id: 'drinks', name: 'Drinks'),
  Category(id: 'transport', name: 'Transport'),
  Category(id: 'shopping', name: 'Shopping'),
  Category(id: 'games', name: 'Games'),
  Category(id: 'bills', name: 'Bills'),
  Category(id: 'study', name: 'Study'),
  Category(id: 'more', name: 'More', needsName: true),
];

/// Income categories from the Add record screen.
const List<Category> incomeCategories = [
  Category(id: 'salary', name: 'Salary', isIncome: true),
  Category(id: 'allowance', name: 'Allowance', isIncome: true),
  Category(id: 'part_time', name: 'Part-time', isIncome: true),
  Category(id: 'gift', name: 'Gift', isIncome: true),
  Category(id: 'sale', name: 'Sale', isIncome: true),
  Category(id: 'other', name: 'Other', isIncome: true, needsName: true),
];
