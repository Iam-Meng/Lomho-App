import 'currency.dart';

class SavingsGoal {
  final String id;
  final String name;
  final Currency currency;
  final double targetAmount;
  final String goal;
  final String? description;
  // TODO: implement saving goal and set business rules

  SavingsGoal({
    required this.id,
    required this.name,
    required this.currency,
    required this.targetAmount,
    required this.goal,
    this.description,
  });
}
