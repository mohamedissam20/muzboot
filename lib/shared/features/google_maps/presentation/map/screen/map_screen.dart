import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/if_text_big_then_slide_helper/dart/if_text_big_then_slide.dart';
import 'package:shopping/user/core/routes.dart';
import 'package:shopping/shared/shared_button/shared_button.dart';

import '../../../../../Themes/color_manager.dart';
import '../../../../../Themes/text_styles.dart';
import '../../../../../loading_dialog/loading_dialog.dart';
import '../controller/google_maps_cubit.dart';
import '../controller/google_maps_states.dart';

class MovingPaceNameModel extends Equatable {
  final bool loadingPlaceName;
  final String hintText;

  const MovingPaceNameModel({
    required this.loadingPlaceName,
    required this.hintText,
  });

  @override
  List<Object?> get props => [loadingPlaceName, hintText];
}

class SetModel {
  final LatLng userLocation;
  final String userTextLocation;

  SetModel(this.userLocation, this.userTextLocation);
}

class GoogleMapScreenModel extends Equatable {
  final LatLng? initialLocation;
  final bool isCreateAccount;

  const GoogleMapScreenModel({
    required this.initialLocation,
    required this.isCreateAccount,
  });

  @override
  List<Object?> get props => [initialLocation, isCreateAccount];
}

class MapScreen extends StatelessWidget {
  final GoogleMapScreenModel googleMapScreenModel;
  const MapScreen({super.key, required this.googleMapScreenModel});

  @override
  Widget build(BuildContext navigationContext) {
    final GoogleMapsCubit cubit = navigationContext.read<GoogleMapsCubit>();

    return BlocListener<GoogleMapsCubit, GoogleMapsStates>(
      listener: (BuildContext listenerContext, state) {
        if (state is ShowEnableLocationDialog) {
          cubit.showLocationDialog(
            context: listenerContext,
            isPermissionDialog: false,
          );
        }
        if (state is ShowPermissionDeniedDialog) {
          cubit.showLocationDialog(
            context: listenerContext,
            isPermissionDialog: true,
          );
        }
        if (state is SetUserLocation) {
          listenerContext.pop(
            SetModel(state.userLocation, state.userTextLocation),
          );
        }
      },
      child: BlocSelector<GoogleMapsCubit, GoogleMapsStates, bool>(
        selector: (GoogleMapsStates state) => state.isSettingUserLocation,
        builder: (BuildContext selectorContext, bool startLoading) {
          return WillPopScope(
            onWillPop: startLoading
                ? () async {
                    return false;
                  }
                : () async {
                    navigationContext.pop();
                    return false;
                  },
            child: Stack(
              children: [
                Scaffold(
                  appBar: AppBar(
                    leading: IconButton(
                      onPressed: () {
                        navigationContext.pop();
                      },
                      padding: EdgeInsetsDirectional.zero,
                      icon: Icon(
                        Icons.arrow_back_ios,
                        size: 24.r,
                        color: ColorManager.themeReverseColor(
                          context: navigationContext,
                        ),
                      ),
                    ),
                    title: Text("Location"),
                  ),
                  body: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              BlocSelector<
                                GoogleMapsCubit,
                                GoogleMapsStates,
                                MapType
                              >(
                                selector: (GoogleMapsStates state) =>
                                    state.mapType,
                                builder:
                                    (
                                      BuildContext mapBuilderContext,
                                      MapType mapType,
                                    ) {
                                      return GoogleMap(
                                        onMapCreated: cubit.onMapCreated,
                                        initialCameraPosition:
                                            cubit.initialCameraPosition!,
                                        mapType: mapType,
                                        onCameraMove: cubit.onCameraMove,
                                        onCameraIdle: cubit.onCameraIdle,
                                        myLocationEnabled: false,
                                        myLocationButtonEnabled: false,
                                        zoomControlsEnabled: false,
                                      );
                                    },
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.only(
                                  bottom: 40.h,
                                ),
                                child: Align(
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.location_pin,
                                    size: 50.0.r,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.all(8.0.r),
                                      child: GestureDetector(
                                        onTap: () async {
                                          await cubit.getCurrentLocation();
                                        },
                                        child: Container(
                                          height: 50.r,
                                          width: 50.r,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: ColorManager.themeSameColor(
                                              context: navigationContext,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.my_location_sharp,
                                            size: 30.r,
                                            color:
                                                ColorManager.themeReverseColor(
                                                  context: navigationContext,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.all(8.0.r),
                                      child: GestureDetector(
                                        onTap: () {
                                          cubit.toggleMapType();
                                        },
                                        child: Container(
                                          height: 50.r,
                                          width: 50.r,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: ColorManager.themeSameColor(
                                              context: navigationContext,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.map,
                                            size: 30.r,
                                            color:
                                                ColorManager.themeReverseColor(
                                                  context: navigationContext,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Align(
                                alignment: Alignment.topRight,
                                child: Padding(
                                  padding: EdgeInsets.all(8.0.r),
                                  child: Container(
                                    width: 45.r,
                                    height: 45.r,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    clipBehavior: Clip.antiAliasWithSaveLayer,
                                    child: Material(
                                      color: ColorManager.themeSameColor(
                                        context: navigationContext,
                                      ),
                                      borderRadius: BorderRadius.circular(10.r),
                                      clipBehavior: Clip.antiAliasWithSaveLayer,
                                      child: InkWell(
                                        onTap: () async {
                                          final result = await navigationContext
                                              .push(Routes.searchPlacesScreen);

                                          if (result != null) {
                                            cubit.handleBackFromSearch(result);
                                          }
                                        },
                                        child: Icon(
                                          Icons.search,
                                          color: ColorManager.themeReverseColor(
                                            context: navigationContext,
                                          ),
                                          size: 30.r,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: double.infinity,
                          height:
                              MediaQuery.sizeOf(navigationContext).height / 10,
                          child: Column(
                            children: [
                              Expanded(
                                child:
                                    BlocSelector<
                                      GoogleMapsCubit,
                                      GoogleMapsStates,
                                      MovingPaceNameModel
                                    >(
                                      selector: (GoogleMapsStates state) =>
                                          MovingPaceNameModel(
                                            loadingPlaceName:
                                                state.loadingPlaceName,
                                            hintText: state.hintText,
                                          ),
                                      builder:
                                          (
                                            BuildContext
                                            movingPlaceManeBuilderState,
                                            MovingPaceNameModel
                                            movingPaceNameModel,
                                          ) {
                                            return Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                movingPaceNameModel
                                                        .loadingPlaceName
                                                    ? LinearProgressIndicator()
                                                    : IfTextBigThenSlide(
                                                        text:
                                                            movingPaceNameModel
                                                                .hintText,
                                                        textStyle:
                                                            TextStyles.font20Regular(
                                                              context:
                                                                  movingPlaceManeBuilderState,
                                                            ),
                                                        ifTextIsNotBig:
                                                            TextPositionIfNotSliding
                                                                .center,
                                                      ),
                                              ],
                                            );
                                          },
                                    ),
                              ),
                              SizedBox(height: 3.h),
                              BlocSelector<
                                GoogleMapsCubit,
                                GoogleMapsStates,
                                bool
                              >(
                                selector: (GoogleMapsStates state) =>
                                    state.canSetLocation,
                                builder:
                                    (
                                      BuildContext
                                      setLocationButtonBuilderContext,
                                      bool canSetLocation,
                                    ) {
                                      return SharedButton(
                                        text: "Set Location",
                                        func: !canSetLocation
                                            ? null
                                            : () {
                                                FocusScope.of(
                                                  setLocationButtonBuilderContext,
                                                ).unfocus();
                                                cubit.setUserLocation(
                                                  isCreateAccount:
                                                      googleMapScreenModel
                                                          .isCreateAccount,
                                                  googleMapScreenModel:
                                                      googleMapScreenModel,
                                                );
                                              },
                                      );
                                    },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ConditionalBuilder(
                  condition: startLoading,
                  builder: (_) => Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.black45,
                    child: LoadingDialog(
                      title: "Please wait...",
                      message: "Setting your location",
                    ),
                  ),
                  fallback: (_) => SizedBox.shrink(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
