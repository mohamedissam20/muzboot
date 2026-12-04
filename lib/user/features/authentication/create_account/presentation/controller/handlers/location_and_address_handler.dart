import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_location_entity.dart';

import '../create_account_cubit.dart';

class LocationAndAddressHandler {
  final CreateAccountCubit cubit;

  bool locationShake = false;
  bool countryShake = false;
  bool cityShake = false;

  LocationAndAddressHandler(this.cubit);

  void selectCountry({required String country}) {
    cubit.selectedCountry = country;
    cubit.emit(cubit.state.copyWith(isValidCountry: true));
  }

  void selectCity({required String city}) {
    cubit.selectedCity = city;
    cubit.emit(cubit.state.copyWith(isValidCity: true));
  }

  void selectLocation({required CreateAccountLocationEntity location}) {
    cubit.userLocation = location;
    cubit.locationCubit.correctFormFieldColor();
    cubit.emit(
      cubit.state.copyWith(
        isVerifiedLocation: true,
        userTextLocation: location.displayName,
      ),
    );
  }

  void cancelSelectedLocation() {
    cubit.userLocation = null;
    cubit.emit(cubit.state.copyWith(userTextLocation: null));
  }

  void togglePreferToRight() {
    if (cubit.userLocation != null) cubit.userLocation = null;
    cubit.emit(
      cubit.state.copyWith(
        isPreferToWriteState: !cubit.state.isPreferToWriteState,
        userTextLocation: null,
        isVerifiedLocation: true,
      ),
    );
    cubit.locationCubit.correctFormFieldColor();
  }

  void submitWithUnselectedCountry() {
    if (cubit.state.isValidCountry) {
      countryShake = true;
      cubit.emit(cubit.state.copyWith(isValidCountry: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        countryShake = false;
      });
    }
  }

  void submitWithUnselectedCity() {
    if (cubit.state.isValidCity) {
      cityShake = true;
      cubit.emit(cubit.state.copyWith(isValidCity: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        cityShake = false;
      });
    }
  }

  void submitWithUnselectedLocation() {
    if (!cubit.state.isPreferToWriteState) {
      locationShake = true;
      cubit.emit(cubit.state.copyWith(isVerifiedLocation: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        locationShake = false;
      });
    } else {
      cubit.locationCubit.onSubmitInvalidForm();
    }
  }

  void submitWithUnVerifiedPhone() {
    cubit.phoneShake = true;
    cubit.emit(cubit.state.copyWith(isValidPhone: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      cubit.phoneShake = false;
    });
  }
}
