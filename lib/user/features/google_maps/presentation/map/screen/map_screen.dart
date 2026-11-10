import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart' as app_settings;
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/utils/dialog.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

import '../../../../../core/components/loading_dialog.dart';
import '../../../../../core/utils/color_manager.dart';
import '../../../../../core/utils/text_styles.dart';
import '../controller/google_maps_cubit.dart';
import '../controller/google_maps_states.dart';

class MapScreen extends StatelessWidget {
  final LatLng? initialLocation;
  const MapScreen({super.key, required this.initialLocation});

  @override
  Widget build(BuildContext navigationContext) {
    final GoogleMapsCubit cubit = navigationContext.read<GoogleMapsCubit>();

    bool isLocationChanged() {
      final initial = initialLocation;
      final current = cubit.currentLocation;

      if (initial == null || current == null) return false;

      return initial.latitude != current.latitude ||
          initial.longitude != current.longitude;
    }

    Future<bool?> enableLocationDialog(BuildContext context) async =>
        await showAppDialog(
          context: context,
          title: 'Location Services Disabled',
          content: 'Please enable location services in Settings.',
          confirmText: 'Open Settings',
          type: DialogType.warning,
        );

    Future<bool?> permissionDeniedDialog(
      BuildContext context,
    ) async => await showAppDialog(
      context: context,
      title: 'Permission Required',
      content:
          'Location permissions are permanently denied. Please enable them from the app settings.',
      confirmText: 'Open Settings',
      type: DialogType.warning,
    );

    return BlocListener<GoogleMapsCubit, GoogleMapsStates>(
      listener: (BuildContext listenerContext, state) async {
        if (state is ShowEnableLocationDialog) {
          final bool? enableLocation = await enableLocationDialog(
            listenerContext,
          );
          if (enableLocation == true) {
            await Geolocator.openLocationSettings();
          }
        } else if (state is ShowPermissionDeniedDialog) {
          if (state.permanentlyDenied) {
            final bool? permissionDenied = await permissionDeniedDialog(
              listenerContext,
            );
            if (permissionDenied == true) {
              await app_settings.openAppSettings();
            }
          } else {
            final bool? retryPermission = await showAppDialog(
              context: listenerContext,
              title: 'Location Permission Required',
              content:
                  'Allow location access to move the map to your current position.',
              confirmText: 'Try Again',
              type: DialogType.warning,
            );
            if (retryPermission == true) {
              await cubit.getCurrentLocation();
            }
          }
        } else if (state is SetUserLocation) {
          listenerContext.pop(
            LocationLatLngAndDisplayNameEntity(
              lat: state.userLocation.latitude,
              lon: state.userLocation.longitude,
              displayName: state.userTextLocation,
            ),
          );
        }
      },
      child: BlocSelector<GoogleMapsCubit, GoogleMapsStates, bool>(
        selector: (GoogleMapsStates state) => state.isSettingLocation,
        builder: (BuildContext selectorContext, bool isSettingLocation) {
          return BackScreen(
            showBackDialog: isLocationChanged(),
            blockBackWhileLoading: isSettingLocation,
            child: Stack(
              children: [
                Scaffold(
                  appBar: AppBar(
                    leading: IconButton(
                      onPressed: () async => handleBack(
                        navigationContext: navigationContext,
                        showBackDialog: isLocationChanged(),
                      ),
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

                                          if (result is LatLng) {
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
                                      ({bool loadingPlaceName, String hintText})
                                    >(
                                      selector: (GoogleMapsStates state) => (
                                        loadingPlaceName:
                                            state.loadingPlaceName,
                                        hintText: state.hintText,
                                      ),
                                      builder:
                                          (
                                            BuildContext
                                            movingPlaceManeBuilderState,
                                            ({
                                              bool loadingPlaceName,
                                              String hintText,
                                            })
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
                                                Text(
                                                  'Address data © OpenStreetMap contributors',
                                                  style:
                                                      TextStyles.font12Regular(
                                                        context:
                                                            movingPlaceManeBuilderState,
                                                      ).copyWith(
                                                        color: ColorManager.grey(
                                                          context:
                                                              movingPlaceManeBuilderState,
                                                        ),
                                                      ),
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
                                                cubit.setLocation(
                                                  locationLatLngAndDisplayNameEntity:
                                                      LocationLatLngAndDisplayNameEntity(
                                                        lat: cubit
                                                            .currentLocation!
                                                            .latitude,
                                                        lon: cubit
                                                            .currentLocation!
                                                            .longitude,
                                                        displayName: cubit
                                                            .state
                                                            .hintText,
                                                      ),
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
                  condition: isSettingLocation,
                  builder: (_) => Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.black45,
                    child: LoadingDialog(),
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
