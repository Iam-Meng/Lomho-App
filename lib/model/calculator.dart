import 'currency.dart';

/// The calculator of Add Record. It has no UI, only the amount and its rules.
class Calculator {
  static const int maxWholeDigits = 10;
  static const int maxDecimalDigits = 2;

  String amount = ''; // what the user sees, for example 12.5
  Currency currency = Currency.usd;
  double? _firstNumber; // the number before + - * /
  String? _operator; // the chosen + - * /, null when there is none
  bool _startNewNumber = false; // the next digit replaces the amount

  // True after + - * / until the user taps =
  bool get isCalculating => _operator != null;

  String? get operationText {
    final operator = _operator;
    final firstNumber = _firstNumber;
    if (operator == null || firstNumber == null) return null;

    final first = _formatOperand(firstNumber);
    if (_startNewNumber || amount.isEmpty) return '$first $operator';
    final second = currency == Currency.khr ? text : amount;
    return '$first $operator $second';
  }

  // Shows Riel with commas: 100000 becomes 100,000
  String get text {
    final number = int.tryParse(amount);
    if (currency == Currency.khr && number != null) {
      return Currency.khr.formatNumber(number);
    }
    return amount;
  }

  String _formatOperand(double value) {
    if (currency == Currency.khr) {
      return currency.formatNumber(value.round());
    }
    return value
        .toStringAsFixed(currency.decimals)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void changeCurrency(Currency newCurrency) {
    currency = newCurrency;
    _firstNumber = null;
    _operator = null;
    _startNewNumber = false;
    // KHR has no decimals: drop them when switching from USD
    if (currency == Currency.khr) amount = amount.split('.').first;
  }

  /// Runs one key. Returns an error message, or null when all is fine.
  String? press(String key) {
    if (key == '+' || key == '-' || key == '*' || key == '/') {
      return _pressOperator(key);
    }
    if (key == '=') return _pressEquals();

    if (key == 'delete') {
      _deleteDigit();
    } else if (key == '.') {
      _addDot();
    } else {
      _addDigit(key);
    }
    return null;
  }

  void _deleteDigit() {
    if (_operator != null && _startNewNumber) {
      amount = '';
      _startNewNumber = false;
    } else if (amount.isNotEmpty) {
      amount = amount.substring(0, amount.length - 1);
      _startNewNumber = false; // after =, the user can fix the result
    }
  }

  void _addDot() {
    if (currency == Currency.khr) return; // Riel has no decimals
    if (_startNewNumber) {
      amount = '0.';
      _startNewNumber = false;
    } else if (amount == '' || amount == '-') {
      amount = '${amount}0.';
    } else if (!amount.contains('.')) {
      amount = '$amount.';
    }
  }

  void _addDigit(String digit) {
    // Replace a lone 0, so we never get "05" or "00"
    final bool replace = _startNewNumber || amount == '0';
    final String newAmount = replace ? digit : '$amount$digit';
    if (!_isWithinLimit(newAmount)) return;
    amount = newAmount;
    _startNewNumber = false;
  }

  String? _pressOperator(String key) {
    if (double.tryParse(amount) == null) return null; // no number yet

    // 1 + 2 + : calculates 1 + 2 first
    if (_operator != null && !_startNewNumber) {
      final String? error = _calculate();
      if (error != null) return error;
    }
    _firstNumber = double.parse(amount);
    _operator = key;
    _startNewNumber = true;
    return null;
  }

  String? _pressEquals() {
    if (_operator == null || _startNewNumber) return null;
    if (double.tryParse(amount) == null) return null;

    final String? error = _calculate();
    if (error != null) return error;
    _firstNumber = null;
    _operator = null;
    _startNewNumber = true;
    return null;
  }

  // Puts the result in amount, or returns an error and changes nothing.
  String? _calculate() {
    final double first = _firstNumber!;
    final double second = double.parse(amount);
    if (_operator == '/' && second == 0) return 'Cannot divide by zero';

    final double result = switch (_operator) {
      '+' => first + second,
      '-' => first - second,
      '*' => first * second,
      _ => first / second,
    };

    String newAmount = result.toStringAsFixed(currency.decimals);
    // 2.50 becomes 2.5 and 3.00 becomes 3
    if (newAmount.contains('.')) {
      newAmount = newAmount.replaceFirst(RegExp(r'\.?0+$'), '');
    }
    if (newAmount == '-0') newAmount = '0';
    if (!_isWithinLimit(newAmount)) return 'Amount is too long';
    amount = newAmount;
    return null;
  }

  // At most 10 digits before the dot and 2 after it
  bool _isWithinLimit(String number) {
    final List<String> parts = number.replaceFirst('-', '').split('.');
    if (parts.first.length > maxWholeDigits) return false;
    return parts.length == 1 || parts.last.length <= maxDecimalDigits;
  }
}
