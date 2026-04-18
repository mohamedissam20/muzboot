bool isValidPrice({required String price}) {
  final RegExp priceRegEx = RegExp(r'^(?!0+$)\d+(\.\d+)?$');
  return priceRegEx.hasMatch(price);
}