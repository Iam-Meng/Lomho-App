import 'package:flutter/material.dart';

enum RecordType { income, expense }

class Category {
  final String id;
  final String name;
  final RecordType type;
  final IconData icon;

  const Category({
    required this.id,
    required this.name,
    required this.type,
    this.icon = Icons.more_horiz,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'],
    name: json['name'],
    type: RecordType.values.byName(json['type']),
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'type': type.name};
}

/// Finds a category again when the saved data is read.
Category findCategory(String id, {Iterable<Category> available = categories}) =>
    available.firstWhere((category) => category.id == id);

// The fixed list of categories the user can choose from.
// Never change an id: the saved records use it.
const List<Category> categories = [
  Category(
    id: 'food',
    name: 'Food',
    type: RecordType.expense,
    icon: Icons.restaurant_outlined,
  ),
  Category(
    id: 'transport',
    name: 'Transport',
    type: RecordType.expense,
    icon: Icons.directions_bus_outlined,
  ),
  Category(
    id: 'study',
    name: 'Study',
    type: RecordType.expense,
    icon: Icons.school_outlined,
  ),
  Category(
    id: 'shopping',
    name: 'Shopping',
    type: RecordType.expense,
    icon: Icons.shopping_bag_outlined,
  ),
  Category(
    id: 'bills',
    name: 'Bills',
    type: RecordType.expense,
    icon: Icons.receipt_long_outlined,
  ),
  Category(id: 'other-expense', name: 'Other', type: RecordType.expense),
  Category(
    id: 'allowance',
    name: 'Allowance',
    type: RecordType.income,
    icon: Icons.account_balance_wallet_outlined,
  ),
  Category(
    id: 'salary',
    name: 'Salary',
    type: RecordType.income,
    icon: Icons.work_outlined,
  ),
  Category(
    id: 'gift',
    name: 'Gift',
    type: RecordType.income,
    icon: Icons.card_giftcard_outlined,
  ),
  Category(id: 'other-income', name: 'Other', type: RecordType.income),
];
