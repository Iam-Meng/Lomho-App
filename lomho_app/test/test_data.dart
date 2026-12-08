import 'package:lomho_app/model/category.dart';
import 'package:lomho_app/model/currency.dart';

const food = Category(id: 'c1', name: 'Food', type: RecordType.expense);
const allowance = Category(
  id: 'c2',
  name: 'Allowance',
  type: RecordType.income,
);

const openingMoney = {Currency.usd: 10000, Currency.khr: 400000};

final day = DateTime(2026, 12, 1);
