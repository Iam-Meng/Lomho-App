

class Category {
  final String id;
  final String name;
  final CategoryDefault? defaultCategory;
  final bool isIncome;
  // TODO: add icon and create new category if not exist in default category

  const Category({
    required this.id,
    required this.name,
    this.defaultCategory,
    this.isIncome = false,
  });
}

enum CategoryDefault {
  food,
  drink,
  bill,
  health,
  entertainment,
  transport,
  donation,
  gift,
  shopping,
  sports,
  travel,
}
