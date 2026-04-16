import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Validation Failures  (for forms, input, and business rule validation)
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all validation failures. Carries the [field] name that failed.
class ValidationFailure extends Failure {
  /// The name of the field that failed validation (e.g. 'email', 'password').
  final String? field;
  const ValidationFailure(
    super.message, {
    this.field,
    super.code,
    super.originalException,
  });

  @override
  List<Object?> get props => [...super.props, field];
}

/// A required field was left empty.
class RequiredFieldFailure extends ValidationFailure {
  const RequiredFieldFailure({String? field})
    : super(
        '${field ?? 'This field'} is required',
        field: field,
        code: 'REQUIRED_FIELD',
      );
}

/// The email address format is invalid.
class InvalidEmailFailure extends ValidationFailure {
  const InvalidEmailFailure({String? field})
    : super('Invalid email address', field: field, code: 'INVALID_EMAIL');
}

/// The phone number format is invalid.
class InvalidPhoneFailure extends ValidationFailure {
  const InvalidPhoneFailure({String? field})
    : super('Invalid phone number', field: field, code: 'INVALID_PHONE');
}

/// The URL format is invalid.
class InvalidUrlFailure extends ValidationFailure {
  const InvalidUrlFailure({String? field})
    : super('Invalid URL', field: field, code: 'INVALID_URL');
}

/// The value is shorter than the minimum allowed length.
class TooShortFailure extends ValidationFailure {
  final int min;
  const TooShortFailure({required this.min, String? field})
    : super(
        'Must be at least $min characters',
        field: field,
        code: 'TOO_SHORT',
      );

  @override
  List<Object?> get props => [...super.props, min];
}

/// The value is longer than the maximum allowed length.
class TooLongFailure extends ValidationFailure {
  final int max;
  const TooLongFailure({required this.max, String? field})
    : super(
        'Must be no more than $max characters',
        field: field,
        code: 'TOO_LONG',
      );

  @override
  List<Object?> get props => [...super.props, max];
}

/// A numeric value is outside the allowed range.
class OutOfRangeFailure extends ValidationFailure {
  final num? min;
  final num? max;
  const OutOfRangeFailure({this.min, this.max, String? field})
    : super(
        'Value must be between ${min ?? '?'} and ${max ?? '?'}',
        field: field,
        code: 'OUT_OF_RANGE',
      );

  @override
  List<Object?> get props => [...super.props, min, max];
}

/// The value does not match the required regular expression pattern.
class RegexMismatchFailure extends ValidationFailure {
  const RegexMismatchFailure(String? field, [super.message = 'Invalid format'])
    : super(field: field, code: 'REGEX_MISMATCH');
}

/// A duplicate value was provided where uniqueness is required.
class DuplicateValueFailure extends ValidationFailure {
  const DuplicateValueFailure({String? field})
    : super(
        '${field ?? 'This value'} already exists',
        field: field,
        code: 'DUPLICATE_VALUE',
      );
}

/// The date or time value is invalid or out of an acceptable range.
class InvalidDateFailure extends ValidationFailure {
  const InvalidDateFailure(
    String? field, [
    super.message = 'Invalid date or time',
  ]) : super(field: field, code: 'INVALID_DATE');
}

/// Two fields that should match (e.g. password + confirm password) do not.
class FieldMismatchFailure extends ValidationFailure {
  const FieldMismatchFailure(
    String? field, [
    super.message = 'Fields do not match',
  ]) : super(field: field, code: 'FIELD_MISMATCH');
}

/// The value contains characters that are not allowed.
class InvalidCharactersFailure extends ValidationFailure {
  const InvalidCharactersFailure(
    String? field, [
    super.message = 'Contains invalid characters',
  ]) : super(field: field, code: 'INVALID_CHARACTERS');
}

/// The file extension or MIME type is not among the accepted ones.
class InvalidFileTypeFailure extends ValidationFailure {
  const InvalidFileTypeFailure(
    String? field, [
    super.message = 'File type not allowed',
  ]) : super(field: field, code: 'INVALID_FILE_TYPE');
}
