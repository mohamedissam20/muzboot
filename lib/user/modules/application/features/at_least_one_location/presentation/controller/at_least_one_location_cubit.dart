import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/location/location_entity.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/domain/use_cases/save_location_use_case.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/domain/use_cases/skip_location_use_case.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/domain/use_cases/get_selected_place_draft_use_case.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/domain/use_cases/save_selected_place_draft_use_case.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

import 'at_least_one_location_states.dart';

class AtLeastOneLocationCubit extends Cubit<AtLeastOneLocationStates> {
  final AuthenticationUserEntity authenticationUserEntity;
  final SaveLocationUseCase saveLocationUseCase;
  final SkipLocationUseCase skipLocationUseCase;
  final GetSelectedPlaceDraftUseCase getSelectedPlaceDraftUseCase;
  final SaveSelectedPlaceDraftUseCase saveSelectedPlaceDraftUseCase;
  final GlobalKey<FormState> locationNameFormKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();
  CancelToken? requestCancelToken;

  AtLeastOneLocationCubit({
    required this.authenticationUserEntity,
    required this.saveLocationUseCase,
    required this.skipLocationUseCase,
    required this.getSelectedPlaceDraftUseCase,
    required this.saveSelectedPlaceDraftUseCase,
  }) : super(AtLeastOneLocationStates.initial()) {
    unawaited(restoreSelectedPlace());
  }

  @override
  void emit(AtLeastOneLocationStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    requestCancelToken?.cancel();
    requestCancelToken = null;
    nameController.dispose();
    nameFocusNode.dispose();
    await super.close();
  }

  void stopLoading() {
    if (isClosed || !state.isLoading) return;

    emit(state.copyWith(isLoading: false));
  }

  Future<void> selectLocation(
    LocationLatLngAndDisplayNameEntity? location,
  ) async {
    if (isClosed || state.isLoading || location == null) return;
    await saveSelectedPlaceDraftUseCase.call(
      accountId: authenticationUserEntity.id,
      location: location,
    );
    if (isClosed || state.isLoading) return;
    emit(state.copyWith(selectedLocation: location, clearError: true));
  }

  Future<void> restoreSelectedPlace() async {
    final Either<Failure, LocationLatLngAndDisplayNameEntity?> result =
        await getSelectedPlaceDraftUseCase.call(
          accountId: authenticationUserEntity.id,
        );
    if (isClosed || state.selectedLocation != null || result.isLeft()) return;

    final LocationLatLngAndDisplayNameEntity? location = result.getOrElse(
      () => throw StateError('Expected a saved location draft'),
    );
    if (location == null) return;

    emit(state.copyWith(selectedLocation: location, clearError: true));
  }

  void onNameChanged(String value) {
    if (isClosed || state.isLoading) return;
    final String normalizedName = value.trim();
    final bool isValid =
        normalizedName.isNotEmpty && normalizedName.length <= 80;
    if ((isValid && !state.isLocationNameValid) ||
        (isValid && state.errorMessage != null)) {
      emit(state.copyWith(isLocationNameValid: true, clearError: true));
    }
  }

  Future<void> save() async {
    if (isClosed || state.isLoading) return;

    final LocationLatLngAndDisplayNameEntity? location = state.selectedLocation;
    final String name = nameController.text.trim();
    if (location == null) {
      emit(state.copyWith(errorMessage: 'Choose a location on the map.'));
      return;
    }
    final bool isValidLocationName =
        locationNameFormKey.currentState?.validate() ?? false;
    emit(state.copyWith(isLocationNameValid: isValidLocationName));
    if (!isValidLocationName) {
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true));
    requestCancelToken?.cancel();
    requestCancelToken = CancelToken();

    final Either<Failure, LocationEntity> result;
    try {
      result = await saveLocationUseCase.call(
        accountId: authenticationUserEntity.id,
        latitude: location.lat.toDouble(),
        longitude: location.lon.toDouble(),
        name: name,
        written: location.displayName,
        cancelToken: requestCancelToken!,
      );
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (isClosed) return;
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a location save failure'),
      );
      emit(state.copyWith(isLoading: false, errorMessage: failure.message));
      return;
    }

    final LocationEntity savedLocationEntity = result.getOrElse(
      () => throw StateError('Expected a saved location'),
    );
    complete(savedLocationEntity: savedLocationEntity);
  }

  Future<void> skip() async {
    if (isClosed || state.isLoading) return;

    emit(state.copyWith(isLoading: true, clearError: true));
    requestCancelToken?.cancel();
    requestCancelToken = CancelToken();

    final Either<Failure, Unit> result;
    try {
      result = await skipLocationUseCase.call(
        accountId: authenticationUserEntity.id,
        cancelToken: requestCancelToken!,
      );
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (isClosed) return;
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a location skip failure'),
      );
      emit(state.copyWith(isLoading: false, errorMessage: failure.message));
      return;
    }

    result.getOrElse(() => throw StateError('Expected a location skip result'));
    complete();
  }

  void complete({LocationEntity? savedLocationEntity}) {
    emit(
      AtLeastOneLocationCompleted(
        authenticationUserEntity: authenticationUserEntity.copyWith(
          remotePreferences: authenticationUserEntity.remotePreferences
              .copyWith(atLeastOneLocationSkipped: true),
        ),
        savedLocationEntity: savedLocationEntity,
        selectedLocation: state.selectedLocation,
        isLocationNameValid: state.isLocationNameValid,
      ),
    );
  }
}
