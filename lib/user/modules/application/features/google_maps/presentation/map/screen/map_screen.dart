import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart' as app_settings;
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/utils/dialog.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';

import '../controller/google_maps_cubit.dart';
import '../controller/google_maps_states.dart';

class MapScreen extends StatelessWidget {
  final LatLng? initialLocation;

  const MapScreen({super.key, required this.initialLocation});

  @override
  Widget build(BuildContext navigationContext) {
    final GoogleMapsCubit cubit = navigationContext.read<GoogleMapsCubit>();
    final ColorScheme colors = Theme.of(navigationContext).colorScheme;

    bool isLocationChanged() {
      final LatLng? initial = initialLocation;
      final LatLng? current = cubit.currentLocation;
      if (initial == null || current == null) return false;

      return initial.latitude != current.latitude ||
          initial.longitude != current.longitude;
    }

    Future<void> showLocationServiceDialog(BuildContext context) async {
      final bool? shouldOpenSettings = await showAppDialog(
        context: context,
        title: 'Location services are off',
        content: 'Turn on location services to find your current position.',
        confirmText: 'Open settings',
        type: DialogType.warning,
      );
      if (shouldOpenSettings == true) await Geolocator.openLocationSettings();
    }

    Future<void> showPermanentPermissionDialog(BuildContext context) async {
      final bool? shouldOpenSettings = await showAppDialog(
        context: context,
        title: 'Location permission required',
        content:
            'Allow location access in app settings to use your current position.',
        confirmText: 'Open settings',
        type: DialogType.warning,
      );
      if (shouldOpenSettings == true) await app_settings.openAppSettings();
    }

    return BlocListener<GoogleMapsCubit, GoogleMapsStates>(
      listener: (BuildContext listenerContext, GoogleMapsStates state) async {
        if (state is ShowEnableLocationDialog) {
          await showLocationServiceDialog(listenerContext);
        } else if (state is ShowPermissionDeniedDialog) {
          if (state.permanentlyDenied) {
            await showPermanentPermissionDialog(listenerContext);
          } else {
            final bool? shouldRetry = await showAppDialog(
              context: listenerContext,
              title: 'Location permission required',
              content:
                  'Allow location access to move the map to your current position.',
              confirmText: 'Try again',
              type: DialogType.warning,
            );
            if (shouldRetry == true) await cubit.getCurrentLocation();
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
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  tooltip: 'Back',
                  onPressed: isSettingLocation
                      ? null
                      : () => handleBack(
                          navigationContext: navigationContext,
                          showBackDialog: isLocationChanged(),
                        ),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                title: const Text('Choose location'),
              ),
              body: Stack(
                children: [
                  BlocSelector<GoogleMapsCubit, GoogleMapsStates, MapType>(
                    selector: (GoogleMapsStates state) => state.mapType,
                    builder: (BuildContext mapContext, MapType mapType) {
                      return GoogleMap(
                        onMapCreated: cubit.onMapCreated,
                        initialCameraPosition:
                            cubit.initialCameraPosition ??
                            const CameraPosition(target: LatLng(0, 0), zoom: 2),
                        mapType: mapType,
                        onCameraMove: cubit.onCameraMove,
                        onCameraIdle: cubit.onCameraIdle,
                        myLocationEnabled: false,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        mapToolbarEnabled: false,
                        compassEnabled: true,
                      );
                    },
                  ),
                  IgnorePointer(
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(0, -18.r),
                        child: Icon(
                          Icons.location_on_rounded,
                          size: 46.r,
                          color: colors.primary,
                          shadows: const [
                            Shadow(color: Colors.black26, blurRadius: 5),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 14.h,
                    start: 16.w,
                    end: 78.w,
                    child: Material(
                      color: colors.surface,
                      elevation: 3,
                      borderRadius: BorderRadius.circular(18.r),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18.r),
                        onTap: () async {
                          final Object? result = await navigationContext.push(
                            ApplicationRoutePaths.searchPlacesScreen,
                          );
                          if (!navigationContext.mounted) return;
                          if (result is LocationLatLngAndDisplayNameEntity) {
                            cubit.handleBackFromSearch(result);
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 15.h,
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search_rounded, color: colors.primary),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  'Search places or addresses',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(navigationContext)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 14.h,
                    end: 16.w,
                    child: Column(
                      children: [
                        PopupMenuButton<MapType>(
                          tooltip: 'Map style',
                          initialValue: cubit.state.mapType,
                          onSelected: cubit.setMapType,
                          itemBuilder: (BuildContext context) => [
                            const PopupMenuItem(
                              value: MapType.normal,
                              child: Row(
                                children: [
                                  Icon(Icons.map_outlined),
                                  SizedBox(width: 12),
                                  Text('Standard'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: MapType.satellite,
                              child: Row(
                                children: [
                                  Icon(Icons.satellite_alt_outlined),
                                  SizedBox(width: 12),
                                  Text('Satellite'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: MapType.terrain,
                              child: Row(
                                children: [
                                  Icon(Icons.terrain),
                                  SizedBox(width: 12),
                                  Text('Terrain'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: MapType.hybrid,
                              child: Row(
                                children: [
                                  Icon(Icons.layers_outlined),
                                  SizedBox(width: 12),
                                  Text('Hybrid'),
                                ],
                              ),
                            ),
                          ],
                          child: Material(
                            color: colors.surface,
                            elevation: 3,
                            shape: const CircleBorder(),
                            child: SizedBox(
                              width: 50.r,
                              height: 50.r,
                              child: Icon(
                                Icons.layers_outlined,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Material(
                          color: colors.surface,
                          elevation: 3,
                          shape: const CircleBorder(),
                          child: IconButton(
                            tooltip: 'Use current location',
                            onPressed: cubit.getCurrentLocation,
                            icon: Icon(
                              Icons.my_location_rounded,
                              color: colors.primary,
                            ),
                            constraints: BoxConstraints.tightFor(
                              width: 50.r,
                              height: 50.r,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: SafeArea(
                      top: false,
                      minimum: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
                      child: Material(
                        color: colors.surface,
                        elevation: 6,
                        borderRadius: BorderRadius.circular(24.r),
                        child: Padding(
                          padding: EdgeInsets.all(18.r),
                          child:
                              BlocSelector<
                                GoogleMapsCubit,
                                GoogleMapsStates,
                                ({
                                  bool canSetLocation,
                                  String hintText,
                                  bool loadingPlaceName,
                                  bool isSettingLocation,
                                })
                              >(
                                selector: (GoogleMapsStates state) => (
                                  canSetLocation: state.canSetLocation,
                                  hintText: state.hintText,
                                  loadingPlaceName: state.loadingPlaceName,
                                  isSettingLocation: state.isSettingLocation,
                                ),
                                builder:
                                    (
                                      BuildContext cardContext,
                                      ({
                                        bool canSetLocation,
                                        String hintText,
                                        bool loadingPlaceName,
                                        bool isSettingLocation,
                                      })
                                      state,
                                    ) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: 42.r,
                                                height: 42.r,
                                                decoration: BoxDecoration(
                                                  color:
                                                      colors.primaryContainer,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons.place_rounded,
                                                  color:
                                                      colors.onPrimaryContainer,
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      state.loadingPlaceName
                                                          ? 'Finding address'
                                                          : 'Selected location',
                                                      style: Theme.of(cardContext)
                                                          .textTheme
                                                          .labelLarge
                                                          ?.copyWith(
                                                            color: colors
                                                                .onSurfaceVariant,
                                                          ),
                                                    ),
                                                    SizedBox(height: 4.h),
                                                    Text(
                                                      state.hintText,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          Theme.of(cardContext)
                                                              .textTheme
                                                              .titleMedium
                                                              ?.copyWith(
                                                                color: colors
                                                                    .onSurface,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                              ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (state.loadingPlaceName) ...[
                                            SizedBox(height: 12.h),
                                            const LinearProgressIndicator(),
                                          ],
                                          SizedBox(height: 14.h),
                                          SizedBox(
                                            width: double.infinity,
                                            height: 52.h,
                                            child: FilledButton.icon(
                                              onPressed:
                                                  !state.canSetLocation ||
                                                      state.isSettingLocation ||
                                                      cubit.currentLocation ==
                                                          null
                                                  ? null
                                                  : () => cubit.setLocation(
                                                      locationLatLngAndDisplayNameEntity:
                                                          LocationLatLngAndDisplayNameEntity(
                                                            lat: cubit
                                                                .currentLocation!
                                                                .latitude,
                                                            lon: cubit
                                                                .currentLocation!
                                                                .longitude,
                                                            displayName:
                                                                state.hintText,
                                                          ),
                                                    ),
                                              icon: state.isSettingLocation
                                                  ? SizedBox(
                                                      width: 18.r,
                                                      height: 18.r,
                                                      child:
                                                          const CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                          ),
                                                    )
                                                  : const Icon(
                                                      Icons
                                                          .check_circle_outline,
                                                    ),
                                              label: Text(
                                                state.isSettingLocation
                                                    ? 'Saving location…'
                                                    : 'Use this location',
                                              ),
                                              style: FilledButton.styleFrom(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        16.r,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 10.h),
                                          Center(
                                            child: Text(
                                              'Address data © OpenStreetMap contributors',
                                              textAlign: TextAlign.center,
                                              style: Theme.of(cardContext)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    color:
                                                        colors.onSurfaceVariant,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                              ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
