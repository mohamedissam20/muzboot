import 'package:shopping/user/features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/countries.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/custom_country_picker_cubit.dart';

import '../helpers.dart';

class CustomCountryPickerHandler {
  final CustomCountryPickerCubit _cubit;

  CustomCountryPickerHandler(this._cubit);

  void selectCountry(Country country) {
    if (_cubit.isClosed) return;
    _cubit.applySelectedCountry(country);
  }

  void searchCountry(String query, {String languageCode = 'en'}) {
    if (_cubit.isClosed) return;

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

    _cubit.applySearch(query, filtered);
  }

  void resetSearch() {
    if (_cubit.isClosed) return;
    _cubit.applySearch('', countriesWithPhoneMetadata);
  }
}
