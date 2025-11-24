class CalculationHistory {
  final DateTime timestamp;
  final String expression;
  final String result;

  CalculationHistory({
    required this.timestamp,
    required this.expression,
    required this.result,
  });
}
