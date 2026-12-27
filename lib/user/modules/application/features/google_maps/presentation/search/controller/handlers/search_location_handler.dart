import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/get_searched_places_use_case.dart';

import '../search_location_cubit.dart';
import '../search_location_states.dart';

class SearchLocationHandler {
  final SearchLocationCubit cubit;
  final GetSearchedPlacesUseCase getSearchedPlacesUseCase;

  CancelToken? searchCancelToken;
  int requestId = 0;

  SearchLocationHandler(this.cubit, {required this.getSearchedPlacesUseCase});

  Future<void> searchHandle({required String text}) async {
    if (cubit.isClosed) return;

    final String searchText = text.trim();
    cancelCurrentRequest();
    final int currentRequestId = ++requestId;

    if (searchText.length < 3) {
      cubit.emit(
        cubit.state.copyWith(
          loadingSearchList: false,
          searchedPlaces: [],
          resultText: searchText.isEmpty
              ? 'Search for a place'
              : 'Enter at least 3 characters.',
        ),
      );
      return;
    }

    searchCancelToken = CancelToken();
    cubit.emit(
      cubit.state.copyWith(
        loadingSearchList: true,
        searchedPlaces: [],
        resultText: 'Searching…',
        hasSearchError: false,
      ),
    );

    try {
      final Either<Failure, List<LocationLatLngAndDisplayNameEntity>> result =
          await getSearchedPlacesUseCase.call(
            searchText: searchText,
            cancelToken: searchCancelToken!,
          );

      if (cubit.isClosed ||
          currentRequestId != requestId ||
          searchCancelToken == null ||
          searchCancelToken!.isCancelled) {
        return;
      }

      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected a place search failure'),
        );
        if (failure is! CancelledRequestFailure) {
          cubit.emit(
            cubit.state.copyWith(
              searchedPlaces: [],
              loadingSearchList: false,
              resultText: failure.message,
              hasSearchError: true,
            ),
          );
        }
        return;
      }

      final List<LocationLatLngAndDisplayNameEntity> places = result.getOrElse(
        () => throw StateError('Expected place search results'),
      );
      cubit.emit(
        cubit.state.copyWith(
          searchedPlaces: places,
          loadingSearchList: false,
          resultText: places.isEmpty ? 'No places found.' : '',
          hasSearchError: false,
        ),
      );
    } finally {
      if (currentRequestId == requestId) {
        searchCancelToken?.cancel();
        searchCancelToken = null;
      }
    }
  }

  void clearSearchResults() {
    if (cubit.isClosed) return;

    cancelCurrentRequest();
    requestId++;
    final String searchText = cubit.controller.text.trim();
    cubit.emit(
      cubit.state.copyWith(
        searchedPlaces: [],
        loadingSearchList: false,
        hasSearchError: false,
        resultText: searchText.isEmpty
            ? 'Search for a place'
            : searchText.length < 3
            ? 'Enter at least 3 characters.'
            : 'Press search to find places.',
      ),
    );
  }

  void goToSearchedPlace({
    required LocationLatLngAndDisplayNameEntity searchedPlace,
  }) {
    if (cubit.isClosed) return;

    FocusManager.instance.primaryFocus?.unfocus();
    cubit.emit(
      GoToSearchedPlace(
        previousState: cubit.state,
        selectedPlace: searchedPlace,
      ),
    );
  }

  void dispose() {
    requestId++;
    cancelCurrentRequest();
  }

  void cancelCurrentRequest() {
    searchCancelToken?.cancel('Cancelled because the search changed.');
    searchCancelToken = null;
  }
}
