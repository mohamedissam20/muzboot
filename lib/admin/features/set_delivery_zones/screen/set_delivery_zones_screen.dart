import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/components/glass_button.dart';
import 'package:shopping/user/core/components/free_draggable_container.dart';
import 'package:shopping/user/core/utils/dialog.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import '../controller/set_delivery_zones_cubit.dart';
import '../controller/set_delivery_zones_states.dart';

class SetDeliveryZonesScreen extends StatelessWidget {
  const SetDeliveryZonesScreen({super.key});

  Future<void> _handleExit(
    BuildContext context,
    SetDeliveryZonesCubit cubit,
  ) async {
    if (!cubit.hasUnsavedChanges) {
      context.pop(cubit.state.zones);
      return;
    }

    final action = await showAppMultiActionDialog(
      context: context,
      title: 'Unsaved changes',
      content: 'Do you want to save your delivery-zone changes before exit?',
      cancelText: 'cancel',
      secondaryText: 'Discard',
      confirmText: 'Save',
      type: DialogType.warning,
    );

    if (!context.mounted) return;
    if (action == AppDialogAction.secondary) {
      context.pop(cubit.initialZonesForDiscard);
    } else if (action == AppDialogAction.confirm) {
      cubit.markCurrentAsSaved();
      context.pop(cubit.state.zones);
    }
  }

  @override
  Widget build(BuildContext navigationContext) {
    final SetDeliveryZonesCubit cubit = navigationContext
        .read<SetDeliveryZonesCubit>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleExit(navigationContext, cubit);
      },
      child: Scaffold(
        body: Stack(
          children: [
            BlocSelector<
              SetDeliveryZonesCubit,
              SetDeliveryZonesStates,
              ({
                MapType mapType,
                bool areIconsLoaded,
                List<DeliveryZone> zones,
                String? activeZoneId,
                int? activeNodeIndex,
                bool isMovingPolygon,
              })
            >(
              selector: (state) => (
                mapType: state.mapType,
                areIconsLoaded: state.areIconsLoaded,
                zones: state.zones,
                activeZoneId: state.activeZoneId,
                activeNodeIndex: state.activeNodeIndex,
                isMovingPolygon: state.isMovingPolygon,
              ),
              builder: (context, mapState) {
                final activeZone = mapState.zones
                    .where((z) => z.id == mapState.activeZoneId)
                    .firstOrNull;

                return GoogleMap(
                  onMapCreated: cubit.onMapCreated,
                  initialCameraPosition: cubit.initialCameraPosition!,
                  mapType: mapState.mapType,
                  onCameraMove: cubit.onCameraMove,
                  onCameraIdle: cubit.onCameraIdle,
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  polygons: mapState.zones.isEmpty
                      ? {}
                      : mapState.zones.map((zone) {
                          bool isSelected = zone.id == mapState.activeZoneId;
                          return Polygon(
                            polygonId: PolygonId('delivery_zone_${zone.id}'),
                            points: zone.points,
                            strokeColor: zone.color,
                            strokeWidth: 3,
                            fillColor: zone.color.withValues(
                              alpha: isSelected ? 0.35 : 0.1,
                            ),
                            consumeTapEvents: true,
                            onTap: () {
                              cubit.setActiveZone(zone.id);
                            },
                          );
                        }).toSet(),
                  markers:
                      mapState.areIconsLoaded == false ||
                          cubit.dotIcon == null ||
                          cubit.centerIcon == null
                      ? {}
                      : {
                          if (activeZone != null)
                            ...activeZone.points.asMap().entries.map((e) {
                              if (mapState.activeNodeIndex == e.key) {
                                return null;
                              }
                              return Marker(
                                markerId: MarkerId('point_${e.key}'),
                                position: e.value,
                                draggable: false,
                                consumeTapEvents: true,
                                anchor: const Offset(0.5, 0.5),
                                icon: cubit.dotIcon!,
                                onTap: () {
                                  cubit.setActiveNode(e.key);
                                },
                              );
                            }).whereType<Marker>(),
                          if (activeZone != null &&
                              activeZone.points.isNotEmpty &&
                              !mapState.isMovingPolygon)
                            Marker(
                              markerId: const MarkerId('polygon_center'),
                              position: cubit.getPolygonCenter,
                              draggable: false,
                              consumeTapEvents: true,
                              anchor: const Offset(0.5, 0.5),
                              icon: cubit.centerIcon!,
                              onTap: () {
                                cubit.setActivePolygonMoving();
                              },
                              zIndexInt: 10,
                            ),
                        }.toSet(),
                );
              },
            ),

            BlocSelector<
              SetDeliveryZonesCubit,
              SetDeliveryZonesStates,
              ({
                int? activeNodeIndex,
                bool isMovingPolygon,
                int pointsLength,
                int totalZones,
                String? activeZoneId,
              })
            >(
              selector: (state) {
                final activeZone = state.zones
                    .where((z) => z.id == state.activeZoneId)
                    .firstOrNull;
                return (
                  activeNodeIndex: state.activeNodeIndex,
                  isMovingPolygon: state.isMovingPolygon,
                  pointsLength: activeZone?.points.length ?? 0,
                  totalZones: state.zones.length,
                  activeZoneId: state.activeZoneId,
                );
              },
              builder: (context, overlayState) {
                return Stack(
                  children: [
                    if (overlayState.activeNodeIndex != null)
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: 30.r,
                          height: 30.r,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 4),
                            ],
                          ),
                        ),
                      ),

                    if (overlayState.isMovingPolygon)
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: 44.r,
                          height: 44.r,
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 4),
                            ],
                          ),
                        ),
                      ),

                    if (overlayState.activeNodeIndex != null ||
                        overlayState.isMovingPolygon)
                      Positioned(
                        bottom: 180.h,
                        left: 12.w,
                        right: 12.w,
                        child: Row(
                          children: [
                            if (overlayState.activeNodeIndex != null &&
                                overlayState.pointsLength > 3)
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => cubit.deleteEdge(),
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                  label: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      "Delete",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 12.h,
                                    ),
                                    elevation: 10,
                                  ),
                                ),
                              ),
                            if (overlayState.activeNodeIndex != null &&
                                overlayState.pointsLength > 3)
                              SizedBox(width: 8.w),
                            if (overlayState.isMovingPolygon &&
                                overlayState.totalZones > 1 &&
                                overlayState.activeZoneId != null)
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    cubit.deleteZone(
                                      overlayState.activeZoneId!,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                  label: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      "Delete Zone",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 12.h,
                                    ),
                                    elevation: 10,
                                  ),
                                ),
                              ),
                            if (overlayState.isMovingPolygon &&
                                overlayState.totalZones > 1 &&
                                overlayState.activeZoneId != null)
                              SizedBox(width: 8.w),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => cubit.cancelMove(),
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    "Cancel",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey.shade700,
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                  elevation: 10,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => cubit.confirmMove(),
                                icon: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                ),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    "Confirm",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                  elevation: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),

            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 130.h,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.55),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: 20.h,
              right: 20.w,
              child: Column(
                children: [
                  GlassButton(
                    buttonColor: ColorManager.appMainColor(
                      context: navigationContext,
                    ),
                    onTap: () {
                      cubit.addNewZone();
                    },
                    child: Row(
                      children: [
                        Icon(
                          Icons.add,
                          size: 30.r,
                          color: ColorManager.themeReverseColor(
                            context: navigationContext,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Add Zone",
                          style: TextStyles.font16Bold(
                            context: navigationContext,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  GlassButton(
                    onTap: () {
                      cubit.fitAllZones();
                    },
                    buttonColor: ColorManager.appMainColor(
                      context: navigationContext,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.fit_screen,
                          size: 30.r,
                          color: ColorManager.themeReverseColor(
                            context: navigationContext,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Fit All",
                          style: TextStyles.font16Bold(
                            context: navigationContext,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  GlassButton(
                    onTap: () {
                      cubit.toggleMapType();
                    },
                    buttonColor: ColorManager.appMainColor(
                      context: navigationContext,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.swap_horiz,
                          size: 30.r,
                          color: ColorManager.themeReverseColor(
                            context: navigationContext,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Map Type",
                          style: TextStyles.font16Bold(
                            context: navigationContext,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: Row(
                  children: [
                    GlassButton(
                      onTap: () => _handleExit(navigationContext, cubit),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18.r,
                        color: ColorManager.themeReverseColor(
                          context: navigationContext,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      'Delivery Zones',
                      style: TextStyles.font16Bold(context: navigationContext)
                          .copyWith(
                            color: ColorManager.themeReverseColor(
                              context: navigationContext,
                            ),
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.4),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                    ),
                    const Spacer(),
                    BlocBuilder<SetDeliveryZonesCubit, SetDeliveryZonesStates>(
                      builder: (context, _) {
                        return Row(
                          children: [
                            GlassButton(
                              onTap: () {
                                if (cubit.canUndo) {
                                  cubit.undoLastChange();
                                }
                              },
                              child: Icon(
                                Icons.undo_rounded,
                                size: 18.r,
                                color: cubit.canUndo
                                    ? ColorManager.themeReverseColor(
                                        context: navigationContext,
                                      )
                                    : ColorManager.themeReverseColor(
                                        context: navigationContext,
                                      ).withValues(alpha: 0.4),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            GlassButton(
                              onTap: () {
                                if (cubit.canRedo) {
                                  cubit.redoLastChange();
                                }
                              },
                              child: Icon(
                                Icons.redo_rounded,
                                size: 18.r,
                                color: cubit.canRedo
                                    ? ColorManager.themeReverseColor(
                                        context: navigationContext,
                                      )
                                    : ColorManager.themeReverseColor(
                                        context: navigationContext,
                                      ).withValues(alpha: 0.4),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            FreeDraggableContainer(
              controller: cubit.draggableController,
              initialPosition: Offset(0.5.sw - 140.w, 0.5.sh),
              child: TwoTabsWidget(),
            ),
          ],
        ),
      ),
    );
  }
}

class TwoTabsWidget extends StatelessWidget {
  const TwoTabsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SetDeliveryZonesCubit>();
    return BlocSelector<SetDeliveryZonesCubit, SetDeliveryZonesStates, int>(
      selector: (state) => state.activeTabIndex,
      builder: (context, selectedIndex) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tabs
            Row(
              children: [
                _buildTab("selected zone", 0, selectedIndex, cubit),
                SizedBox(width: 12.w),
                _buildTab("manage zones", 1, selectedIndex, cubit),
              ],
            ),

            SizedBox(height: 12.h),

            // Content (color changes)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: ConditionalBuilder(
                condition: selectedIndex == 0,
                builder: (context) {
                  return const SelectedZoneWidget();
                },
                fallback: (context) {
                  return const ManageZonesWidget();
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTab(
    String title,
    int index,
    int selectedIndex,
    SetDeliveryZonesCubit cubit,
  ) {
    final isSelected = selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          cubit.changeTab(index);
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            color: isSelected ? Colors.black : Colors.grey[300],
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Center(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SelectedZoneWidget extends StatelessWidget {
  const SelectedZoneWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SetDeliveryZonesCubit>();
    return BlocSelector<
      SetDeliveryZonesCubit,
      SetDeliveryZonesStates,
      ({int pointsLength, bool hasActiveZone})
    >(
      selector: (state) {
        final activeZone = state.zones
            .where((z) => z.id == state.activeZoneId)
            .firstOrNull;
        return (
          pointsLength: activeZone?.points.length ?? 0,
          hasActiveZone: activeZone != null,
        );
      },
      builder: (context, zoneData) {
        return Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Zone Geometry",
                style: TextStyles.font16Bold(context: context),
              ),
              SizedBox(height: 8.h),
              Text(
                "Drag the boundary pins to reshape your delivery zone. Add more edges for precise control, or move the center pin to reposition the entire area.",
                style: TextStyles.font12Regular(
                  context: context,
                ).copyWith(color: ColorManager.grey(context: context)),
              ),
              SizedBox(height: 16.h),
              if (zoneData.hasActiveZone)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Edges: ${zoneData.pointsLength} / 20",
                      style: TextStyles.font14Bold(context: context),
                    ),
                    if (zoneData.pointsLength < 20)
                      ElevatedButton.icon(
                        onPressed: () => cubit.addEdge(),
                        icon: Icon(Icons.add, size: 18.r),
                        label: const Text("Add"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorManager.appMainColor(
                            context: context,
                          ),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                      ),
                  ],
                )
              else
                Text(
                  "No zone selected.",
                  style: TextStyles.font14Bold(
                    context: context,
                  ).copyWith(color: ColorManager.grey(context: context)),
                ),
            ],
          ),
        );
      },
    );
  }
}

class ManageZonesWidget extends StatelessWidget {
  const ManageZonesWidget({super.key});

  Future<void> _showRenameZoneDialog(
    BuildContext context,
    SetDeliveryZonesCubit cubit,
    DeliveryZone zone,
  ) async {
    final existingNames = cubit.state.zones
        .where((z) => z.id != zone.id)
        .map((z) => z.name.trim().toLowerCase())
        .toSet();

    final result = await showAppInputDialog(
      context: context,
      title: 'Rename Zone',
      content: 'Enter a new name for this delivery zone.',
      cancelText: 'Cancel',
      confirmText: 'Save',
      hintText: 'Zone name',
      initialValue: zone.name,
      disableConfirmIfUnchanged: true,
      validator: (value) {
        if (value.isEmpty) {
          return 'Zone name is required';
        }
        if (existingNames.contains(value.toLowerCase())) {
          return 'This zone name already exists';
        }
        return null;
      },
      type: DialogType.info,
    );

    if (result != null && result.isNotEmpty) {
      cubit.renameZone(id: zone.id, name: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SetDeliveryZonesCubit>();
    return BlocSelector<
      SetDeliveryZonesCubit,
      SetDeliveryZonesStates,
      ({List<DeliveryZone> zones, String? activeZoneId})
    >(
      selector: (state) =>
          (zones: state.zones, activeZoneId: state.activeZoneId),
      builder: (context, zoneState) {
        return Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (zoneState.zones.isEmpty)
                Text(
                  "No zones added yet.",
                  style: TextStyles.font12Regular(
                    context: context,
                  ).copyWith(color: ColorManager.grey(context: context)),
                )
              else
                Container(
                  constraints: BoxConstraints(maxHeight: 250.h),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < zoneState.zones.length; i++)
                          Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: Builder(
                              builder: (context) {
                                final zone = zoneState.zones[i];
                                final isSelected =
                                    zone.id == zoneState.activeZoneId;
                                return GestureDetector(
                                  onTap: () => cubit.setActiveZone(zone.id),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 8.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: zone.color.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? zone.color
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 16.r,
                                          height: 16.r,
                                          decoration: BoxDecoration(
                                            color: zone.color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                zone.name,
                                                style:
                                                    TextStyles.font14Bold(
                                                      context: context,
                                                    ).copyWith(
                                                      color: isSelected
                                                          ? zone.color
                                                          : null,
                                                    ),
                                              ),
                                              Text(
                                                "${zone.points.length} nodes",
                                                style: TextStyles.font12Regular(
                                                  context: context,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () =>
                                              _showRenameZoneDialog(
                                                context,
                                                cubit,
                                                zone,
                                              ),
                                          icon: Icon(
                                            Icons.edit_outlined,
                                            color: ColorManager.appMainColor(
                                              context: context,
                                            ),
                                            size: 22.r,
                                          ),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                        SizedBox(width: 10.w),
                                        if (zoneState.zones.length > 1)
                                          IconButton(
                                            onPressed: () =>
                                                cubit.deleteZone(zone.id),
                                            icon: Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                              size: 24.r,
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
