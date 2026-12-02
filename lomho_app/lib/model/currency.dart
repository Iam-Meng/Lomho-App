enum Currency {
  usd('\$', 'Dollar'),
  riel('៛', 'Riel');

  final String symbol;
  final String label;

  const Currency(this.symbol, this.label);
}

/// Default Exchange Rate: 1$ = 4100៛
const int defaultRate = 4100;
