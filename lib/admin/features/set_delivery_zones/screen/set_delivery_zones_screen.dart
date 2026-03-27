import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/components/glass_button.dart';
import 'package:shopping/shared/components/free_draggable_container.dart';
import 'package:shopping/shared/utils/color_manager.dart';
import 'package:shopping/shared/utils/text_styles.dart';
import '../controller/set_delivery_zones_cubit.dart';
import '../controller/set_delivery_zones_states.dart';

class SetDeliveryZonesScreen extends StatelessWidget {
  const SetDeliveryZonesScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    final SetDeliveryZonesCubit cubit = navigationContext
        .read<SetDeliveryZonesCubit>();

    return Scaffold(
      body: Stack(
        children: [
          BlocSelector<
            SetDeliveryZonesCubit,
            SetDeliveryZonesStates,
            ({
              MapType mapType,
              bool areIconsLoaded,
              List<LatLng> polygonPoints,
              int? activeNodeIndex,
              bool isMovingPolygon,
            })
          >(
            selector: (state) => (
              mapType: state.mapType,
              areIconsLoaded: state.areIconsLoaded,
              polygonPoints: state.polygonPoints,
              activeNodeIndex: state.activeNodeIndex,
              isMovingPolygon: state.isMovingPolygon,
            ),
            builder: (context, mapState) {
              return GoogleMap(
                onMapCreated: cubit.onMapCreated,
                initialCameraPosition: cubit.initialCameraPosition!,
                mapType: mapState.mapType,
                onCameraMove: cubit.onCameraMove,
                onCameraIdle: cubit.onCameraIdle,
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                polygons: mapState.polygonPoints.isEmpty
                    ? {}
                    : {
                        Polygon(
                          polygonId: const PolygonId('delivery_zone_poly'),
                          points: mapState.polygonPoints,
                          strokeColor: ColorManager.appMainColor(
                            context: navigationContext,
                          ),
                          strokeWidth: 3,
                          fillColor: ColorManager.appMainColor(
                            context: navigationContext,
                          ).withValues(alpha: 0.2),
                        ),
                      },
                markers:
                    mapState.areIconsLoaded == false ||
                        cubit.dotIcon == null ||
                        cubit.centerIcon == null
                    ? {}
                    : {
                        ...mapState.polygonPoints.asMap().entries.map((e) {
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
                        if (mapState.polygonPoints.isNotEmpty &&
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
                            zIndex: 10,
                          ),
                      }.toSet(),
              );
            },
          ),

          BlocSelector<
            SetDeliveryZonesCubit,
            SetDeliveryZonesStates,
            ({int? activeNodeIndex, bool isMovingPolygon, int pointsLength})
          >(
            selector: (state) => (
              activeNodeIndex: state.activeNodeIndex,
              isMovingPolygon: state.isMovingPolygon,
              pointsLength: state.polygonPoints.length,
            ),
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
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (overlayState.activeNodeIndex != null &&
                              overlayState.pointsLength > 3)
                            Padding(
                              padding: EdgeInsets.only(right: 12.w),
                              child: ElevatedButton.icon(
                                onPressed: () => cubit.deleteEdge(),
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  "Delete Edge",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24.w,
                                    vertical: 12.h,
                                  ),
                                  elevation: 10,
                                ),
                              ),
                            ),
                          ElevatedButton.icon(
                            onPressed: () => cubit.confirmMove(),
                            icon: const Icon(Icons.check, color: Colors.white),
                            label: const Text(
                              "Confirm Location",
                              style: TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.symmetric(
                                horizontal: 24.w,
                                vertical: 12.h,
                              ),
                              elevation: 10,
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
                  onTap: () {
                    cubit.toggleMapType();
                  },
                  child: Icon(
                    Icons.add,
                    size: 30.r,
                    color: ColorManager.themeReverseColor(
                      context: navigationContext,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                GlassButton(
                  onTap: () {
                    cubit.toggleMapType();
                  },
                  child: Icon(
                    Icons.map,
                    size: 30.r,
                    color: ColorManager.themeReverseColor(
                      context: navigationContext,
                    ),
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
                    onTap: () => navigationContext.pop(),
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
                ],
              ),
            ),
          ),

          FreeDraggableContainer(
            controller: cubit.draggableController,
            initialPosition: Offset(0.5.sw - 140.w, 0.75.sh),
            child: TwoTabsWidget(),
          ),
        ],
      ),
    );
  }
}

class TwoTabsWidget extends StatefulWidget {
  const TwoTabsWidget({super.key});

  @override
  State<TwoTabsWidget> createState() => _TwoTabsWidgetState();
}

class _TwoTabsWidgetState extends State<TwoTabsWidget> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Tabs
        Row(
          children: [
            _buildTab("selected zone", 0),
            SizedBox(width: 12.w),
            _buildTab("manage zones", 1),
          ],
        ),

        const SizedBox(height: 12),

        // Content (color changes)
        Container(
          width: double.infinity,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: ConditionalBuilder(
            condition: selectedIndex == 0,
            builder: (context) {
              return SelectedZoneWidget();
            },
            fallback: (context) {
              return ManageZonesWidget();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.black : Colors.grey[300],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              title,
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
    return BlocSelector<SetDeliveryZonesCubit, SetDeliveryZonesStates, int>(
      selector: (state) => state.polygonPoints.length,
      builder: (context, pointsLength) {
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
                "Drag the pins on the map to adjust the shape. You can add more edges to create complex zones.",
                style: TextStyles.font12Regular(
                  context: context,
                ).copyWith(color: ColorManager.grey(context: context)),
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Edges: $pointsLength / 20",
                    style: TextStyles.font14Bold(context: context),
                  ),
                  if (pointsLength < 20)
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

  @override
  Widget build(BuildContext context) {
    return Center(child: Text("manage zones"));
  }
}


// حلو اوووي لحد كدا....
// انا عايز بقا زرار الadd الي تحت دا يكون بيعمل create new zone وعايز الfeature تبقا اضافة اكتر من zone 
// وطبعا يبقا في في الاعتبار ان الzones تبقا ب الوان مختلفة وكمان يبقا في مراعاة للselected zone عشان مجيش اعمل add node في zone 1 الاقيه عملهالي في zone 2 فبالتالي كدا هناخد في الاعتبار ان في selected zone وكمان هنخلي الselected zone يبقا فيها opacity اكتر من الباقي 
// وثانيا بقا الsection بتاع manage zones دا هيبقا اسم كل زون و لونه وكام node وبالنسبة للاسم فيبقا zone1 . zone2 وهكذا

// فاهمنييييييييييي






// enable delete edge 




// المثلث كبير وبيبدا ب mark اصلا 



// make me able to change glass button color