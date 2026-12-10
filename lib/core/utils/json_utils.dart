/// Helpers for reading/writing backend JSON.
library;

/// Date-only value as the backend expects it (LocalDate): yyyy-MM-dd.
String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime? parseDate(dynamic v) {
  if (v is String && v.isNotEmpty) return DateTime.tryParse(v);
  return null;
}

/// First non-null value among [keys].
dynamic pick(Map<String, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final v = json[k];
    if (v != null) return v;
  }
  return null;
}

int? asInt(dynamic v) => v is num ? v.toInt() : (v is String ? int.tryParse(v) : null);

double? asDouble(dynamic v) => v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);

String? asString(dynamic v) => v?.toString();
