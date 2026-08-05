/// Tolerant integer parsing: Kick's API sometimes returns numeric fields as
/// strings (e.g. `"followers_count": "140581"`).
int? toIntOrNull(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
