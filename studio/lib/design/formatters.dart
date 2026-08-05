String compactNumber(int n) {
  if (n >= 1000000) return _compact(n / 1000000, 'M');
  if (n >= 1000) return _compact(n / 1000, 'K');
  return '$n';
}

String _compact(double value, String unit) {
  final rounded = value.round();
  if ((value - rounded).abs() < 0.05) return '$rounded$unit';
  return '${value.toStringAsFixed(1)}$unit';
}
