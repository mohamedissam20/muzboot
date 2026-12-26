/// Reads JSON fields and reports invalid values with their field name.
class JsonValueReader {
  /// Reads an exact type. Use [requiredDouble] to accept both int and double.
  static T requiredValue<T>(Map<String, dynamic> json, String key) {
    final T? value = optionalValue<T>(json, key);
    if (value == null) {
      throw FormatException('JSON is missing a valid $key value.');
    }
    return value;
  }

  static T? optionalValue<T>(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value == null) return null;
    return valueOf<T>(value, key);
  }

  static T valueOf<T>(Object? value, String key) {
    if (value is! T || (value is num && !value.isFinite)) {
      throw FormatException('JSON has an invalid $key value.');
    }
    return value;
  }

  static String requiredString(Map<String, dynamic> json, String key) {
    final String value = requiredValue<String>(json, key).trim();
    if (value.isEmpty) {
      throw FormatException('JSON is missing a valid $key string.');
    }
    return value;
  }

  static String? optionalString(Map<String, dynamic> json, String key) =>
      optionalValue<String>(json, key);

  static int requiredInt(Map<String, dynamic> json, String key) =>
      requiredValue<int>(json, key);

  static int? optionalInt(Map<String, dynamic> json, String key) =>
      optionalValue<int>(json, key);

  static num requiredNum(Map<String, dynamic> json, String key) =>
      requiredValue<num>(json, key);

  static num? optionalNum(Map<String, dynamic> json, String key) =>
      optionalValue<num>(json, key);

  static double requiredDouble(Map<String, dynamic> json, String key) =>
      requiredNum(json, key).toDouble();

  static double? optionalDouble(Map<String, dynamic> json, String key) =>
      optionalNum(json, key)?.toDouble();

  static bool requiredBool(Map<String, dynamic> json, String key) =>
      requiredValue<bool>(json, key);

  static bool? optionalBool(Map<String, dynamic> json, String key) =>
      optionalValue<bool>(json, key);

  static T requiredEnum<T extends Enum>(
    Map<String, dynamic> json,
    String key,
    List<T> values,
  ) {
    final String name = requiredString(json, key);
    return enumValue(name, key, values);
  }

  static T? optionalEnum<T extends Enum>(
    Map<String, dynamic> json,
    String key,
    List<T> values,
  ) {
    final String? name = optionalString(json, key);
    return name == null ? null : enumValue(name, key, values);
  }

  static T enumValue<T extends Enum>(String name, String key, List<T> values) {
    for (final T value in values) {
      if (value.name == name) return value;
    }
    throw FormatException('JSON has an invalid $key enum value.');
  }

  /// Reads an ISO 8601 date string using Dart's date parser.
  static DateTime requiredDateTime(Map<String, dynamic> json, String key) {
    final String value = requiredString(json, key);
    final DateTime? date = DateTime.tryParse(value);
    if (date == null) throw FormatException('JSON has an invalid $key date.');
    return date;
  }

  static DateTime? optionalDateTime(Map<String, dynamic> json, String key) {
    if (json[key] == null) return null;
    return requiredDateTime(json, key);
  }

  static Map<String, dynamic> mapValue(Object? value, String key) {
    if (value is! Map || value.keys.any((Object? key) => key is! String)) {
      throw FormatException('JSON has an invalid $key object.');
    }
    return Map<String, dynamic>.from(value);
  }

  static Map<String, dynamic> requiredMap(
    Map<String, dynamic> json,
    String key,
  ) => mapValue(json[key], key);

  /// Missing or null objects become an empty map.
  static Map<String, dynamic> optionalMap(
    Map<String, dynamic> json,
    String key,
  ) {
    final Object? value = json[key];
    return value == null ? <String, dynamic>{} : mapValue(value, key);
  }

  /// Reads a list of values, or converts each item with [parseItem].
  static List<T> requiredList<T>(
    Map<String, dynamic> json,
    String key, {
    T Function(Object? value)? parseItem,
  }) {
    final List<dynamic> items = requiredValue<List<dynamic>>(json, key);
    final List<T> values = <T>[];
    for (int index = 0; index < items.length; index++) {
      final String itemKey = '$key[$index]';
      values.add(
        parseItem == null
            ? valueOf<T>(items[index], itemKey)
            : parseItem(items[index]),
      );
    }
    return values;
  }

  /// Missing or null lists become an empty list.
  static List<T> optionalList<T>(
    Map<String, dynamic> json,
    String key, {
    T Function(Object? value)? parseItem,
  }) {
    if (json[key] == null) return <T>[];
    return requiredList<T>(json, key, parseItem: parseItem);
  }

  static List<T> requiredModelList<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    return requiredList<T>(
      json,
      key,
      parseItem: (Object? value) => fromJson(mapValue(value, key)),
    );
  }

  /// Missing or null model lists become an empty list.
  static List<T> optionalModelList<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (json[key] == null) return <T>[];
    return requiredModelList<T>(json, key, fromJson);
  }

  static List<Map<String, dynamic>> optionalMapList(
    Map<String, dynamic> json,
    String key,
  ) {
    return optionalList<Map<String, dynamic>>(
      json,
      key,
      parseItem: (Object? value) => mapValue(value, key),
    );
  }
}
