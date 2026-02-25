int? tryParseEtaMinutes(String raw) {
  final match = RegExp(r'(\\d+)').firstMatch(raw);
  if (match == null) return null;
  return int.tryParse(match.group(1)!);
}

