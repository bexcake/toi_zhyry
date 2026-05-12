String readString(dynamic value) => value == null ? '' : value.toString();

bool readBool(dynamic value) {
  if (value is bool) {
    return value;
  }
  final normalized = readString(value).toLowerCase();
  return normalized == 'true' || normalized == '1';
}

int readInt(dynamic value) {
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(readString(value)) ?? 0;
}

double readDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(readString(value).replaceAll(',', '.')) ?? 0;
}

DateTime? readDateTime(dynamic value) {
  final source = readString(value);
  return source.isEmpty ? null : DateTime.tryParse(source);
}

List<String> readStringList(dynamic value) {
  if (value is! List) {
    return const [];
  }
  return value
      .map((item) => readString(item))
      .where((item) => item.isNotEmpty)
      .toList();
}
