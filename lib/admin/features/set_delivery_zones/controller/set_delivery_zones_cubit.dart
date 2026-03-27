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
    centerIcon = await _createCircleBitmap(Colors.orange, 44);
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
    if (state.polygonPoints.isEmpty) return const LatLng(0, 0);
    double lat = 0;
    double lng = 0;
    for (var p in state.polygonPoints) {
      lat += p.latitude;
      lng += p.longitude;
    }
    return LatLng(
      lat / state.polygonPoints.length,
      lng / state.polygonPoints.length,
    );
  }

  void setActiveNode(int index) {
    if (index < 0 || index >= state.polygonPoints.length) return;
    mapController?.animateCamera(
      CameraUpdate.newLatLng(state.polygonPoints[index]),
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
    if (state.activeNodeIndex == null) return;
    if (state.polygonPoints.length <= 3)
      return; // Polygon must have at least 3 points

    List<LatLng> points = List.from(state.polygonPoints);
    points.removeAt(state.activeNodeIndex!);

    emit(state.copyWith(polygonPoints: points, activeNodeIndex: null));
  }

  void initPolygonIfNeeded() {
    if (state.polygonPoints.isNotEmpty) return;

    // Default center or current location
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
    emit(state.copyWith(polygonPoints: points));
  }

  void addEdge() {
    if (state.polygonPoints.length >= 20) return;
    List<LatLng> points = List.from(state.polygonPoints);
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
      emit(state.copyWith(polygonPoints: points));
    }
  }

  void updatePointPosition(int index, LatLng newPos) {
    List<LatLng> points = List.from(state.polygonPoints);
    if (index >= 0 && index < points.length) {
      points[index] = newPos;
      emit(state.copyWith(polygonPoints: points));
    }
  }

  void onCameraMove(CameraPosition position) {
    currentLocation = position.target;

    if (state.activeNodeIndex != null) {
      updatePointPosition(state.activeNodeIndex!, position.target);
    } else if (state.isMovingPolygon && _lastCenter != null) {
      LatLng newCenter = position.target;
      double dLat = newCenter.latitude - _lastCenter!.latitude;
      double dLng = newCenter.longitude - _lastCenter!.longitude;

      List<LatLng> newPoints = state.polygonPoints.map((p) {
        return LatLng(p.latitude + dLat, p.longitude + dLng);
      }).toList();

      _lastCenter = newCenter;
      emit(state.copyWith(polygonPoints: newPoints));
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
}
