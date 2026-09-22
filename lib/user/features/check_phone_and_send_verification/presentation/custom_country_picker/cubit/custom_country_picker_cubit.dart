import 'package:flutter_bloc/flutter_bloc.dart';

import 'countries.dart';
import 'custom_country_picker_states.dart';
import 'helpers.dart';
class CustomCountryPickerCubit extends Cubit<CustomCountryPickerStates> {
  CustomCountryPickerCubit() : super(CustomCountryPickerStates.initial());

  void selectCountry(Country country) {
    emit(state.copyWith(selectedCountry: country));
  }

  void searchCountry(String query, {String languageCode = 'en'}) {
    List<Country> filtered;
    if (query.isEmpty) {
      filtered = countries.toList();
    } else {
      filtered = countries.stringSearch(query).toList();
    }

    // Sort the filtered list by localized name
    filtered.sort(
      (a, b) => a
          .localizedName(languageCode)
          .compareTo(b.localizedName(languageCode)),
    );

    emit(state.copyWith(searchQuery: query, filteredCountries: filtered));
  }

  void resetSearch() {
    emit(state.copyWith(searchQuery: "", filteredCountries: countries));
  }
}
