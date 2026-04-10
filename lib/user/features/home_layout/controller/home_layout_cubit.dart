import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/set_user_location_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/domain/use_cases/refresh_token_use_case.dart';
import 'package:shopping/user/core/methods/get_user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/methods/get_user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/features/home_layout/controller/home_layout_states.dart';

import '../../../../shared/app_constants.dart';
import '../../../core/constants.dart';

class HomeLayoutCubit extends Cubit<HomeLayoutStates> {
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final SetUserLocationUseCase setUserLocationUseCase;

  HomeLayoutCubit({
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    required this.setUserLocationUseCase,
  }) : super(HomeLayoutStates.initial());

  final List<String> titles = ["Home", "Favorites"];

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void emit(HomeLayoutStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;

  @override
  Future<void> close() {
    refreshTokenCancelToken?.cancel();
    getUserCancelToken?.cancel();
    getLikesCancelToken?.cancel();
    return super.close();
  }

  bool guestMode = false;

  Future<void> retry({required bool isGuestMode}) async {
    if (Constants.user != null) {
      return;
    }

    if (isGuestMode) {
      guestMode = true;
      emit(state.copyWith(loadingState: SuccessfulLoading()));
      return;
    }

    guestMode = false;

    emit(state.copyWith(loadingState: Loading()));

    refreshTokenCancelToken?.cancel();
    refreshTokenCancelToken = CancelToken();

    final refreshResult = await refreshTokenUseCase.call(
      refreshToken: AppConstants.refreshToken!,
      cancelToken: refreshTokenCancelToken!,
    );

    if (refreshResult.isLeft()) {
      final failure = refreshResult.swap().getOrElse(() => throw Exception());
      emit(state.copyWith(loadingState: FailureLoading(failure.message)));
      return;
    }

    /// 5️⃣ Success refresh token
    final resultEntity = refreshResult.getOrElse(() => throw Exception());
    AppConstants.accessToken = resultEntity.accessToken;

    /// =========================================================
    /// 6️⃣ Get User
    /// =========================================================

    getUserCancelToken?.cancel();
    getUserCancelToken = CancelToken();

    final getUserResult = await getUserUseCase.call(
      userId: resultEntity.userId,
      accessToken: resultEntity.accessToken,
      cancelToken: getUserCancelToken!,
    );

    if (getUserResult.isLeft()) {
      final failure = getUserResult.swap().getOrElse(() => throw Exception());
      emit(state.copyWith(loadingState: FailureLoading(failure.message)));
      return;
    }

    final userEntity = getUserResult.getOrElse(() => throw Exception());
    Constants.user = userEntity;

    /// =========================================================
    /// 7️⃣ Get Likes
    /// =========================================================
    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final getLikesResult = await getLikesUseCase.call(
      accessToken: resultEntity.accessToken,
      userId: userEntity.id!,
      cancelToken: getLikesCancelToken!,
    );

    if (getLikesResult.isLeft()) {
      final failure = getLikesResult.swap().getOrElse(() => throw Exception());
      emit(state.copyWith(loadingState: FailureLoading(failure.message)));
      return;
    }

    final likes = getLikesResult.getOrElse(() => []);
    Constants.appCubit.emit(Constants.appCubit.state.copyWith(likes: likes));

    emit(
      state.copyWith(
        image: userEntity.image,
        firstname: userEntity.firstname,
        lastname: userEntity.lastname,
        writtenLocation: userEntity.writtenLocation,
        loadingState: SuccessfulLoading(),
      ),
    );
  }

  void setUserLocation({
    required String writtenLocation,
    required LatLng latLng,
  }) {
    Constants.user = Constants.user!.copyWith(
      writtenLocation: writtenLocation,
      lat: latLng.latitude,
      lng: latLng.longitude,
    );
    emit(state.copyWith(writtenLocation: writtenLocation));
  }

  void setNameAndImage({
    required String firstname,
    required String lastname,
    required String? image,
  }) => emit(
    state.copyWith(firstname: firstname, lastname: lastname, image: image),
  );
}

class DrawerTapsModel extends Equatable {
  static const Map<int, Map<String, dynamic>> drawerTaps = {
    0: {"label": "Payment methods", "icon": Icons.payment_sharp},
    1: {"label": "Address", "icon": Icons.location_on_sharp},
    2: {"label": "Cart", "icon": Icons.shopping_cart},
    3: {"label": "About us", "icon": Icons.people},
    4: {"label": "Support", "icon": Icons.support_agent_sharp},
    5: {"label": "Rate us", "icon": Icons.star_rate_sharp},
    6: {"label": "Trz us", "icon": Icons.star_rate_sharp},
  };
  final String label;
  final IconData icon;

  const DrawerTapsModel({required this.label, required this.icon});

  factory DrawerTapsModel.fromJson({required int number}) {
    return DrawerTapsModel(
      label: drawerTaps[number]!["label"],
      icon: drawerTaps[number]!["icon"],
    );
  }

  @override
  List<Object?> get props => [label, icon];
}
