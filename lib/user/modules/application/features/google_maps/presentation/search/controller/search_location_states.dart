import 'package:equatable/equatable.dart';
import '../../../domain/entities/searched_location_entity.dart';

class SearchLocationStates extends Equatable {
  final List<LocationLatLngAndDisplayNameEntity> searchedPlaces;
  final bool loadingSearchList;
  final String resultText;
  final bool hasSearchError;

  const SearchLocationStates({
    required this.searchedPlaces,
    required this.loadingSearchList,
    required this.resultText,
    required this.hasSearchError,
  });

  factory SearchLocationStates.initial() {
    return SearchLocationStates(
      searchedPlaces: [],
      loadingSearchList: false,
      resultText: 'Search for a place',
      hasSearchError: false,
    );
  }

  SearchLocationStates copyWith({
    List<LocationLatLngAndDisplayNameEntity>? searchedPlaces,
    bool? loadingSearchList,
    String? resultText,
    bool? hasSearchError,
  }) {
    return SearchLocationStates(
      searchedPlaces: searchedPlaces ?? this.searchedPlaces,
      loadingSearchList: loadingSearchList ?? this.loadingSearchList,
      resultText: resultText ?? this.resultText,
      hasSearchError: hasSearchError ?? this.hasSearchError,
    );
  }

  @override
  List<Object?> get props => [
    searchedPlaces,
    loadingSearchList,
    resultText,
    hasSearchError,
  ];
}

class GoToSearchedPlace extends SearchLocationStates {
  final LocationLatLngAndDisplayNameEntity selectedPlace;
  GoToSearchedPlace({
    required SearchLocationStates previousState,
    required this.selectedPlace,
  }) : super(
         searchedPlaces: previousState.searchedPlaces,
         loadingSearchList: previousState.loadingSearchList,
         resultText: previousState.resultText,
         hasSearchError: previousState.hasSearchError,
       );

  @override
  List<Object?> get props => super.props + [selectedPlace];
}
