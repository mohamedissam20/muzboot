bool isValidPhone({
  required String value,
  required bool isOneLength,
  int? theLength,
  int? minLength,
  int? maxLength,
}) {
  if (isOneLength) {
    return theLength != null && value.length == theLength;
  } else {
    return minLength != null &&
        maxLength != null &&
        minLength <= maxLength &&
        minLength <= value.length &&
        value.length <= maxLength;
  }
}
