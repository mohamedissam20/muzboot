import 'dart:math';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/admin/features/set_delivery_zones/controller/set_delivery_zones_states.dart';
import 'package:shopping/shared/components/free_draggable_container.dart';

class SetDeliveryZonesCubit extends Cubit<SetDeliveryZonesStates> {
  SetDeliveryZonesCubit() : super(SetDeliveryZonesStates.initial());

  LatLng? currentLocation;
  GoogleMapController? mapController;
  CameraPosition? initialCameraPosition;
  final FreeDraggableController draggableController = FreeDraggableController();

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    initIcons();
  }

  BitmapDescriptor? dotIcon;
  BitmapDescriptor? centerIcon;

  Future<void> initIcons() async {
    if (dotIcon != null) return;
    dotIcon = await _createCircleBitmap(Colors.blue, 30);
    centerIcon = await _createCircleBitmap(Colors.orange, 28);
    emit(state.copyWith(areIconsLoaded: true));
  }

  Future<BitmapDescriptor> _createCircleBitmap(Color color, double size) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint = Paint()..color = color;

    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2 - 4, paint);

    final ui.Image image = await pictureRecorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final Uint8List uint8List = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(uint8List);
  }

  LatLng get getPolygonCenter {
    if (state.activeZoneId == null || state.zones.isEmpty) {
      return const LatLng(0, 0);
    }
    final activeZone = state.zones.firstWhere(
      (z) => z.id == state.activeZoneId,
      orElse: () => state.zones.first,
    );
    if (activeZone.points.isEmpty) return const LatLng(0, 0);

    double lat = 0;
    double lng = 0;
    for (var p in activeZone.points) {
      lat += p.latitude;
      lng += p.longitude;
    }
    return LatLng(
      lat / activeZone.points.length,
      lng / activeZone.points.length,
    );
  }

  void setActiveNode(int index) {
    if (state.activeZoneId == null) return;
    final activeZone = state.zones.firstWhere(
      (z) => z.id == state.activeZoneId,
    );
    if (index < 0 || index >= activeZone.points.length) return;
    mapController?.animateCamera(
      CameraUpdate.newLatLng(activeZone.points[index]),
    );
    emit(state.copyWith(activeNodeIndex: index, isMovingPolygon: false));
  }

  LatLng? _lastCenter;
  void setActivePolygonMoving() {
    _lastCenter = getPolygonCenter;
    mapController?.animateCamera(CameraUpdate.newLatLng(_lastCenter!));
    emit(state.copyWith(isMovingPolygon: true, activeNodeIndex: null));
  }

  void confirmMove() {
    _lastCenter = null;
    emit(state.copyWith(activeNodeIndex: null, isMovingPolygon: false));
  }

  void deleteEdge() {
    if (state.activeZoneId == null || state.activeNodeIndex == null) return;
    final activeZone = state.zones.firstWhere(
      (z) => z.id == state.activeZoneId,
    );
    if (activeZone.points.length <= 3) return;

    List<LatLng> points = List.from(activeZone.points);
    points.removeAt(state.activeNodeIndex!);

    final updatedZone = activeZone.copyWith(points: points);
    final updatedZones = state.zones
        .map((z) => z.id == updatedZone.id ? updatedZone : z)
        .toList();

    emit(state.copyWith(zones: updatedZones, activeNodeIndex: null));
  }

  void initPolygonIfNeeded() {
    if (state.zones.isNotEmpty) return;
    addNewZone();
  }

  void addNewZone() {
    LatLng center =
        currentLocation ?? const LatLng(29.3152704076674, 30.852594673633572);
    double offset = 0.005; // rough translation of radius
    List<LatLng> points = [];
    for (int i = 0; i < 3; i++) {
      double angle = (i * 2 * pi) / 3;
      points.add(
        LatLng(
          center.latitude + offset * cos(angle),
          center.longitude + offset * sin(angle),
        ),
      );
    }

    int newIndex = state.zones.length + 1;
    String id = DateTime.now().microsecondsSinceEpoch.toString();
    Color color = _getAvailableColor();
    DeliveryZone newZone = DeliveryZone(
      id: id,
      name: "zone$newIndex",
      color: color,
      points: points,
    );

    emit(
      state.copyWith(
        zones: [...state.zones, newZone],
        activeZoneId: id,
        activeNodeIndex: null,
        isMovingPolygon: false,
      ),
    );
    if (mapController != null && center.latitude != 0) {
      mapController?.animateCamera(CameraUpdate.newLatLng(center));
    }
  }

  void deleteZone(String id) {
    if (state.zones.length <= 1) return;

    final updatedZones = state.zones.where((z) => z.id != id).toList();

    // Re-sequence zone names
    for (int i = 0; i < updatedZones.length; i++) {
      updatedZones[i] = updatedZones[i].copyWith(name: "zone${i + 1}");
    }

    String? newActiveId = state.activeZoneId;
    if (state.activeZoneId == id) {
      newActiveId = updatedZones.last.id;
    }

    emit(
      state.copyWith(
        zones: updatedZones,
        activeZoneId: newActiveId,
        isMovingPolygon: false,
        activeNodeIndex: null,
      ),
    );
  }

  Color _getAvailableColor() {
    const colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.brown,
      Colors.cyan,
    ];
    final usedColors = state.zones.map((z) => z.color).toSet();
    for (var color in colors) {
      if (!usedColors.contains(color)) {
        return color;
      }
    }
    return colors[state.zones.length % colors.length];
  }

  void setActiveZone(String id) {
    if (state.activeZoneId == id) return;

    emit(
      state.copyWith(
        activeZoneId: id,
        activeNodeIndex: null,
        isMovingPolygon: false,
      ),
    );

    final center = getPolygonCenter;
    if (center.latitude != 0 && center.longitude != 0) {
      mapController?.animateCamera(CameraUpdate.newLatLng(center));
    }
  }

  void addEdge() {
    if (state.activeZoneId == null) return;
    final activeZone = state.zones.firstWhere(
      (z) => z.id == state.activeZoneId,
    );
    if (activeZone.points.length >= 20) return;
    List<LatLng> points = List.from(activeZone.points);
    if (points.length < 3) return;

    double maxDistSq = -1;
    int insertIndex = -1;
    LatLng newPoint = points.first;

    for (int i = 0; i < points.length; i++) {
      int nextIndex = (i + 1) % points.length;
      LatLng p1 = points[i];
      LatLng p2 = points[nextIndex];

      double dx = p1.longitude - p2.longitude;
      double dy = p1.latitude - p2.latitude;
      double distSq = dx * dx + dy * dy;

      if (distSq > maxDistSq) {
        maxDistSq = distSq;
        insertIndex = nextIndex;
        newPoint = LatLng(
          (p1.latitude + p2.latitude) / 2.0,
          (p1.longitude + p2.longitude) / 2.0,
        );
      }
    }

    if (insertIndex != -1) {
      points.insert(insertIndex, newPoint);
      final updatedZone = activeZone.copyWith(points: points);
      final updatedZones = state.zones
          .map((z) => z.id == updatedZone.id ? updatedZone : z)
          .toList();
      emit(state.copyWith(zones: updatedZones));
    }
  }

  void updatePointPosition(int index, LatLng newPos) {
    if (state.activeZoneId == null) return;
    final activeZone = state.zones.firstWhere(
      (z) => z.id == state.activeZoneId,
    );
    List<LatLng> points = List.from(activeZone.points);

    if (index >= 0 && index < points.length) {
      points[index] = newPos;
      final updatedZone = activeZone.copyWith(points: points);
      final updatedZones = state.zones
          .map((z) => z.id == updatedZone.id ? updatedZone : z)
          .toList();
      emit(state.copyWith(zones: updatedZones));
    }
  }

  void onCameraMove(CameraPosition position) {
    currentLocation = position.target;

    if (state.activeZoneId != null) {
      if (state.activeNodeIndex != null) {
        updatePointPosition(state.activeNodeIndex!, position.target);
      } else if (state.isMovingPolygon && _lastCenter != null) {
        LatLng newCenter = position.target;
        double dLat = newCenter.latitude - _lastCenter!.latitude;
        double dLng = newCenter.longitude - _lastCenter!.longitude;

        final activeZone = state.zones.firstWhere(
          (z) => z.id == state.activeZoneId,
        );
        List<LatLng> newPoints = activeZone.points.map((p) {
          return LatLng(p.latitude + dLat, p.longitude + dLng);
        }).toList();

        _lastCenter = newCenter;
        final updatedZone = activeZone.copyWith(points: newPoints);
        final updatedZones = state.zones
            .map((z) => z.id == updatedZone.id ? updatedZone : z)
            .toList();
        emit(state.copyWith(zones: updatedZones));
      }
    }
  }

  void onCameraIdle({LatLng? initialLocation}) {
    draggableController.hideRight();
    if (currentLocation == null) {
      if (initialLocation != null) {
        initialCameraPosition = CameraPosition(
          target: initialLocation,
          zoom: 18.0,
        );
      } else {
        initialCameraPosition = CameraPosition(
          target: const LatLng(29.3152704076674, 30.852594673633572),
          zoom: 18.0,
        );
      }
      onCameraMove(initialCameraPosition!);
    }

    initPolygonIfNeeded(); // Init the 3-edge shape if needed
  }

  void toggleMapType() {
    emit(
      state.copyWith(
        mapType: state.mapType == MapType.normal
            ? MapType.hybrid
            : MapType.normal,
      ),
    );
  }

  void changeTab(int index) {
    if (state.activeTabIndex == index) return;
    emit(state.copyWith(activeTabIndex: index));
  }
}
