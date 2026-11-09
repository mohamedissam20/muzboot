import 'countries.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:phone_numbers_parser/metadata.dart';

/// Countries with metadata for validating mobile numbers that can receive SMS.
final List<Country> countriesWithPhoneMetadata = List.unmodifiable(
  countries.where((country) {
    final isoCode = isoCodeConversionMap[country.code];
    return isoCode != null &&
        (metadataLengthsByIsoCode[isoCode]?.mobile.isNotEmpty ?? false);
  }),
);

extension CountryPhoneNumbering on Country {
  /// Returns the international calling code, excluding national area prefixes.
  ///
  /// The country list stores some NANP territory prefixes (for example, 345)
  /// where the international calling code is actually shared (+1).
  String get phoneCallingCode {
    final isoCode = isoCodeConversionMap[code];
    return isoCode == null
        ? dialCode
        : metadataByIsoCode[isoCode]?.countryCode ?? dialCode;
  }
}

bool isNumeric(String s) =>
    RegExp(r'^\+?\d+$').hasMatch(s.trim().replaceAll(RegExp(r'[\s()-]'), ''));

String removeDiacritics(String str) {
  var withDia =
      'ÀÁÂÃÄÅàáâãäåÒÓÔÕÕÖØòóôõöøÈÉÊËèéêëðÇçÐÌÍÎÏìíîïÙÚÛÜùúûüÑñŠšŸÿýŽž';
  var withoutDia =
      'AAAAAAaaaaaaOOOOOOOooooooEEEEeeeeeCcDIIIIiiiiUUUUuuuuNnSsYyyZz';

  for (int i = 0; i < withDia.length; i++) {
    str = str.replaceAll(withDia[i], withoutDia[i]);
  }

  return str;
}

extension CountryExtensions on List<Country> {
  List<Country> stringSearch(String search) {
    search = removeDiacritics(search.toLowerCase().trim());
    var dialCodeQuery = search.replaceAll(RegExp(r'[\s+()-]'), '');
    if (dialCodeQuery.startsWith('00')) {
      dialCodeQuery = dialCodeQuery.substring(2);
    }
    return where(
      (country) => isNumeric(search)
          ? country.phoneCallingCode.startsWith(dialCodeQuery)
          : removeDiacritics(
                  country.name.replaceAll("+", "").toLowerCase(),
                ).contains(search) ||
                country.nameTranslations.values.any(
                  (element) =>
                      removeDiacritics(element.toLowerCase()).contains(search),
                ),
    ).toList();
  }
}
