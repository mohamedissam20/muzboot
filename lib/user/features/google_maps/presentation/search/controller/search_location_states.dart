import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../domain/entities/searched_location_entity.dart';

class SearchLocationStates extends Equatable {
  final List<LocationLatLngAndDisplayNameEntity> searchedPlaces;
  final bool loadingSearchList;
  final String resultText;

  const SearchLocationStates({
    required this.searchedPlaces,
    required this.loadingSearchList,
    required this.resultText,
  });

  factory SearchLocationStates.initial() {
    return SearchLocationStates(
      searchedPlaces: [],
      loadingSearchList: false,
      resultText: 'type to get places',
    );
  }

  SearchLocationStates copyWith({
    List<LocationLatLngAndDisplayNameEntity>? searchedPlaces,
    bool? loadingSearchList,
    String? resultText,
  }) {
    return SearchLocationStates(
      searchedPlaces: searchedPlaces ?? this.searchedPlaces,
      loadingSearchList: loadingSearchList ?? this.loadingSearchList,
      resultText: resultText ?? this.resultText,
    );
  }

  @override
  List<Object?> get props => [searchedPlaces, loadingSearchList, resultText];
}

class GoToSearchedPlace extends SearchLocationStates {
  final LatLng searchedPlacePosition;
  GoToSearchedPlace({
    required SearchLocationStates previousState,
    required this.searchedPlacePosition,
  }) : super(
         searchedPlaces: previousState.searchedPlaces,
         loadingSearchList: previousState.loadingSearchList,
         resultText: previousState.resultText,
       );

  @override
  List<Object?> get props => super.props + [searchedPlacePosition];
}
