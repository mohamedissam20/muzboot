import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/google_maps/presentation/search/controller/search_location_states.dart';
import '../../../domain/entities/searched_location_entity.dart';
import '../../../domain/use_cases/get_searched_places_use_case.dart';

class SearchLocationCubit extends Cubit<SearchLocationStates> {
  final GetSearchedPlacesUseCase getSearchedPlacesUseCase;
  SearchLocationCubit({required this.getSearchedPlacesUseCase})
    : super(SearchLocationStates.initial());

  TextEditingController controller = TextEditingController();
  CancelToken cancelToken = CancelToken();

  @override
  void emit(SearchLocationStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelToken.cancel();
    return super.close();
  }

  Future<void> searchHandle({required String text}) async {
    if (!cancelToken.isCancelled) {
      cancelToken.cancel("Cancelled due to new request.");
    }
    cancelToken = CancelToken();

    if (text.trim().isEmpty || text.trim().length < 3) {
      if (cancelToken.isCancelled) return;
      emit(state.copyWith(loadingSearchList: false, searchedPlaces: []));
      return;
    }

    emit(state.copyWith(loadingSearchList: true, searchedPlaces: []));

    final Either<AppError, List<LocationLatLngAndDisplayNameEntity>> result =
        await getSearchedPlacesUseCase.call(
          searchText: text,
          cancelToken: cancelToken,
        );

    return result.fold(
      (AppError failure) {
        if (failure is! CancelledRequestFailure) {
          emit(
            state.copyWith(
              searchedPlaces: [],
              loadingSearchList: false,
              resultText: failure.message,
            ),
          );
        }
      },
      (List<LocationLatLngAndDisplayNameEntity> places) {
        emit(
          state.copyWith(
            searchedPlaces: places,
            loadingSearchList: false,
            resultText: "no results found",
          ),
        );
      },
    );
  }

  Future<void> goToSearchedPlace({
    required LocationLatLngAndDisplayNameEntity searchedPlace,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    emit(
      GoToSearchedPlace(
        previousState: state,
        searchedPlacePosition: LatLng(
          searchedPlace.lat.toDouble(),
          searchedPlace.lon.toDouble(),
        ),
      ),
    );
  }
}
