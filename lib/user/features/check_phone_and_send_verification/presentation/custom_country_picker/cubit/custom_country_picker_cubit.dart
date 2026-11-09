import 'package:flutter_bloc/flutter_bloc.dart';

import 'countries.dart';
import 'custom_country_picker_states.dart';
import 'handlers/custom_country_picker_handler.dart';
import 'helpers.dart';

class CustomCountryPickerCubit extends Cubit<CustomCountryPickerStates> {
  late final CustomCountryPickerHandler customCountryPickerHandler;

  CustomCountryPickerCubit() : super(CustomCountryPickerStates.initial()) {
    customCountryPickerHandler = CustomCountryPickerHandler(this);
  }

  void applySelectedCountry(Country country) {
    emit(state.copyWith(selectedCountry: country));
  }

  void applySearch(String query, List<Country> filtered) {
    emit(state.copyWith(searchQuery: query, filteredCountries: filtered));
  }

  void applyResetSearch() {
    emit(
      state.copyWith(
        searchQuery: '',
        filteredCountries: countriesWithPhoneMetadata,
      ),
    );
  }

  void selectCountry(Country country) =>
      customCountryPickerHandler.selectCountry(country);

  void searchCountry(String query, {String languageCode = 'en'}) =>
      customCountryPickerHandler.searchCountry(
        query,
        languageCode: languageCode,
      );

  void resetSearch() => customCountryPickerHandler.resetSearch();
}
