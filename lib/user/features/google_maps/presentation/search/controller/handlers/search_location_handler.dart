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

  SearchLocationHandler(
    this._cubit, {
    required this.getSearchedPlacesUseCase,
  });

  Future<void> searchHandle({required String text}) async {
    if (_cubit.isClosed) return;

    if (!_cubit.cancelToken.isCancelled) {
      _cubit.cancelToken.cancel('Cancelled due to new request.');
    }
    _cubit.cancelToken = CancelToken();

    if (text.trim().isEmpty || text.trim().length < 3) {
      if (_cubit.cancelToken.isCancelled) return;
      _cubit.emit(_cubit.state.copyWith(loadingSearchList: false, searchedPlaces: []));
      return;
    }

    _cubit.emit(_cubit.state.copyWith(loadingSearchList: true, searchedPlaces: []));

    final Either<Failure, List<LocationLatLngAndDisplayNameEntity>> result =
        await getSearchedPlacesUseCase.call(
          searchText: text,
          cancelToken: _cubit.cancelToken,
        );

    if (_cubit.isClosed) return;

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
            resultText: 'no results found',
          ),
        );
      },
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
    _cubit.cancelToken.cancel();
  }
}
