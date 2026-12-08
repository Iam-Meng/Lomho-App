enum RecordType { income, expense }

class Category {
  final String id;
  final String name;
  final RecordType type;

  const Category({required this.id, required this.name, required this.type});
}
