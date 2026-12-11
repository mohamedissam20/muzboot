import '../countries.dart';
import '../custom_country_picker_cubit.dart';
import '../helpers.dart';

class CustomCountryPickerHandler {
  final CustomCountryPickerCubit cubit;

  CustomCountryPickerHandler(this.cubit);

  void selectCountry(Country country) {
    if (cubit.isClosed) return;
    cubit.applySelectedCountry(country);
  }

  void searchCountry(String query, {String languageCode = 'en'}) {
    if (cubit.isClosed) return;

    List<Country> filtered;
    if (query.isEmpty) {
      filtered = countriesWithPhoneMetadata.toList();
    } else {
      filtered = countriesWithPhoneMetadata.stringSearch(query).toList();
    }

    filtered.sort(
      (a, b) => a
          .localizedName(languageCode)
          .compareTo(b.localizedName(languageCode)),
    );

    cubit.applySearch(query, filtered);
  }

  void resetSearch() {
    if (cubit.isClosed) return;
    cubit.applySearch('', countriesWithPhoneMetadata);
  }
}
