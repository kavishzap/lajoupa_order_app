class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double value) => 'Rs ${value.toStringAsFixed(2)}';
}
