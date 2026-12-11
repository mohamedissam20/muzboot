bool isValidPrice({required String price}) {
  final RegExp priceRegEx = RegExp(r'^(?=.*[1-9])\d+(\.\d+)?$');
  return priceRegEx.hasMatch(price);
}
