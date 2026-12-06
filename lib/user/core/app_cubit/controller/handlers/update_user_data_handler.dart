import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import '../app_cubit.dart';

class UpdateUserDataHandler {
  final AppCubit _cubit;

  UpdateUserDataHandler(this._cubit);

  void setUserLocation({
    required String writtenLocation,
    required LatLng latLng,
  }) {
    AppConstants.user = AppConstants.user!.copyWith(
      writtenLocation: writtenLocation,
      lat: latLng.latitude,
      lng: latLng.longitude,
    );
    _cubit.emit(_cubit.state.copyWith(writtenLocation: writtenLocation));
  }

  void setNameAndImage({
    required String firstname,
    required String lastname,
    required String? image,
  }) =>
      _cubit.emit(
        _cubit.state.copyWith(
          firstName: firstname,
          lastName: lastname,
          image: image,
        ),
      );

  void clearAppData() {
    AppConstants.refreshToken = null;
    AppConstants.accessToken = null;
    AppConstants.user = null;
    _cubit.emit(
      _cubit.state.copyWith(
        likes: [],
        likedItems: [],
        image: null,
        firstName: null,
        lastName: null,
        writtenLocation: null,
      ),
    );
  }
}
