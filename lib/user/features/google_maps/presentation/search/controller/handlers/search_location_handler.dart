import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/get_searched_places_use_case.dart';

import '../search_location_cubit.dart';
import '../search_location_states.dart';

class SearchLocationHandler {
  final SearchLocationCubit _cubit;
  final GetSearchedPlacesUseCase getSearchedPlacesUseCase;
  int _requestId = 0;

  SearchLocationHandler(this._cubit, {required this.getSearchedPlacesUseCase});

  Future<void> searchHandle({required String text}) async {
    if (_cubit.isClosed) return;

    final String searchText = text.trim();
    _cancelCurrentRequest();
    final int requestId = ++_requestId;

    if (searchText.length < 3) {
      _cubit.emit(
        _cubit.state.copyWith(
          loadingSearchList: false,
          searchedPlaces: [],
          resultText: searchText.isEmpty
              ? 'type to get places'
              : 'type at least 3 characters',
        ),
      );
      return;
    }

    final CancelToken requestToken = CancelToken();
    _cubit.cancelToken = requestToken;
    _cubit.emit(
      _cubit.state.copyWith(
        loadingSearchList: true,
        searchedPlaces: [],
        resultText: 'searching...',
      ),
    );

    final Either<Failure, List<LocationLatLngAndDisplayNameEntity>> result =
        await getSearchedPlacesUseCase.call(
          searchText: searchText,
          cancelToken: requestToken,
        );

    if (_cubit.isClosed ||
        requestToken.isCancelled ||
        requestId != _requestId ||
        !identical(requestToken, _cubit.cancelToken)) {
      return;
    }

    result.fold(
      (Failure failure) {
        if (failure is! CancelledRequestFailure) {
          _cubit.emit(
            _cubit.state.copyWith(
              searchedPlaces: [],
              loadingSearchList: false,
              resultText: failure.message,
            ),
          );
        }
      },
      (List<LocationLatLngAndDisplayNameEntity> places) {
        _cubit.emit(
          _cubit.state.copyWith(
            searchedPlaces: places,
            loadingSearchList: false,
            resultText: places.isEmpty ? 'no results found' : '',
          ),
        );
      },
    );
  }

  void clearSearchResults() {
    if (_cubit.isClosed) return;

    _cancelCurrentRequest();
    _requestId++;
    final String searchText = _cubit.controller.text.trim();
    _cubit.emit(
      _cubit.state.copyWith(
        searchedPlaces: [],
        loadingSearchList: false,
        resultText: searchText.isEmpty
            ? 'type to get places'
            : searchText.length < 3
            ? 'type at least 3 characters'
            : 'press search to find places',
      ),
    );
  }

  Future<void> goToSearchedPlace({
    required LocationLatLngAndDisplayNameEntity searchedPlace,
  }) async {
    if (_cubit.isClosed) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _cubit.emit(
      GoToSearchedPlace(
        previousState: _cubit.state,
        searchedPlacePosition: LatLng(
          searchedPlace.lat.toDouble(),
          searchedPlace.lon.toDouble(),
        ),
      ),
    );
  }

  void dispose() {
    _requestId++;
    _cancelCurrentRequest();
  }

  void _cancelCurrentRequest() {
    if (!_cubit.cancelToken.isCancelled) {
      _cubit.cancelToken.cancel('Cancelled because the search changed.');
    }
  }
}
