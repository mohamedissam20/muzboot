bool isValidPhone({
  required String value,
  required bool iSOneLength,
  int? theLength,
  int? minLength,
  int? maxLength,
}) {
  if (iSOneLength) {
    return value.length == theLength!;
  } else {
    return minLength! <= value.length && value.length <= maxLength!;
  }
}