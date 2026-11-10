import 'package:flutter/material.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_location_entity.dart';

import '../create_account_cubit.dart';

class LocationAndAddressHandler {
  final CreateAccountCubit _cubit;

  bool locationShake = false;
  bool countryShake = false;
  bool cityShake = false;

  LocationAndAddressHandler(this._cubit);

  void selectCountry({required String country}) {
    _cubit.selectedCountry = country;
    _cubit.emit(_cubit.state.copyWith(isValidCountry: true));
  }

  void selectCity({required String city}) {
    _cubit.selectedCity = city;
    _cubit.emit(_cubit.state.copyWith(isValidCity: true));
  }

  void selectLocation({required CreateAccountLocationEntity location}) {
    _cubit.userLocation = location;
    _cubit.locationCubit.correctFormFieldColor();
    _cubit.emit(
      _cubit.state.copyWith(
        isVerifiedLocation: true,
        userTextLocation: location.displayName,
      ),
    );
  }

  void cancelSelectedLocation() {
    _cubit.userLocation = null;
    _cubit.emit(_cubit.state.copyWith(userTextLocation: null));
  }

  void togglePreferToRight() {
    if (_cubit.userLocation != null) _cubit.userLocation = null;
    _cubit.emit(
      _cubit.state.copyWith(
        isPreferToWriteState: !_cubit.state.isPreferToWriteState,
        userTextLocation: null,
        isVerifiedLocation: true,
      ),
    );
    _cubit.locationCubit.correctFormFieldColor();
  }

  void submitWithUnselectedCountry() {
    if (_cubit.state.isValidCountry) {
      countryShake = true;
      _cubit.emit(_cubit.state.copyWith(isValidCountry: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        countryShake = false;
      });
    }
  }

  void submitWithUnselectedCity() {
    if (_cubit.state.isValidCity) {
      cityShake = true;
      _cubit.emit(_cubit.state.copyWith(isValidCity: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        cityShake = false;
      });
    }
  }

  void submitWithUnselectedLocation() {
    if (!_cubit.state.isPreferToWriteState) {
      locationShake = true;
      _cubit.emit(_cubit.state.copyWith(isVerifiedLocation: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        locationShake = false;
      });
    } else {
      _cubit.locationCubit.onSubmitInvalidForm();
    }
  }

  void submitWithUnVerifiedPhone() {
    _cubit.phoneShake = true;
    _cubit.emit(_cubit.state.copyWith(isValidPhone: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit.phoneShake = false;
    });
  }
}
