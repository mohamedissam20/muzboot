import '../failure.dart';

class FormatFailure extends Failure {
  const FormatFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class JsonParseFailure extends FormatFailure {
  const JsonParseFailure({
    super.message = 'Failed to parse JSON',
    required super.rawError,
    required super.stackTrace,
  });
}

class XmlParseFailure extends FormatFailure {
  const XmlParseFailure({
    super.message = 'Failed to parse XML',
    required super.rawError,
    required super.stackTrace,
  });
}

class CsvParseFailure extends FormatFailure {
  const CsvParseFailure({
    super.message = 'Failed to parse CSV',
    required super.rawError,
    required super.stackTrace,
  });
}

class SchemaValidationFailure extends FormatFailure {
  const SchemaValidationFailure({
    super.message = 'Data does not conform to the expected schema',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnsupportedEncodingFailure extends FormatFailure {
  const UnsupportedEncodingFailure({
    super.message = 'Unsupported data encoding',
    required super.rawError,
    required super.stackTrace,
  });
}

class TextDecodingFailure extends FormatFailure {
  const TextDecodingFailure({
    super.message = 'Failed to decode text data',
    required super.rawError,
    required super.stackTrace,
  });
}
