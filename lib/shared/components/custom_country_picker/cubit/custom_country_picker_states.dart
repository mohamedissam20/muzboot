import 'package:equatable/equatable.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/countries.dart';

class CustomCountryPickerStates extends Equatable {
  final Country selectedCountry;
  final String searchQuery;
  final List<Country> filteredCountries;

  const CustomCountryPickerStates({
    required this.selectedCountry,
    required this.searchQuery,
    required this.filteredCountries,
  });

  factory CustomCountryPickerStates.initial() {
    // Default to Egypt if available, or the first country in the list.
    final defaultCountry = countries.firstWhere(
      (element) => element.code == "EG",
      orElse: () => countries.first,
    );
    return CustomCountryPickerStates(
      selectedCountry: defaultCountry,
      searchQuery: "",
      filteredCountries: countries,
    );
  }

  CustomCountryPickerStates copyWith({
    Country? selectedCountry,
    String? searchQuery,
    List<Country>? filteredCountries,
  }) {
    return CustomCountryPickerStates(
      selectedCountry: selectedCountry ?? this.selectedCountry,
      searchQuery: searchQuery ?? this.searchQuery,
      filteredCountries: filteredCountries ?? this.filteredCountries,
    );
  }

  @override
  List<Object?> get props => [selectedCountry, searchQuery, filteredCountries];
}
