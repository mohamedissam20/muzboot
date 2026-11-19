import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/admin/features/set_delivery_zones/controller/set_delivery_zones_states.dart';
import 'package:shopping/user/core/components/free_draggable_container.dart';

class SetDeliveryZonesCubit extends Cubit<SetDeliveryZonesStates> {
  SetDeliveryZonesCubit() : super(SetDeliveryZonesStates.initial());

  LatLng? currentLocation;
  GoogleMapController? mapController;
  CameraPosition? initialCameraPosition;
  final FreeDraggableController draggableController = FreeDraggableController();

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    initIcons();
    if (_fitAllAfterMapReady && state.zones.isNotEmpty) {
      _fitAllAfterMapReady = false;
      fitAllZones();
    }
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

    return BitmapDescriptor.bytes(uint8List);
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

  LatLng? _lastCenter;
  String? _movementZoneId;
  List<LatLng>? _movementStartPoints;

  void _captureMovementSnapshotIfNeeded() {
    if (state.activeZoneId == null) return;

    if (_movementZoneId == state.activeZoneId && _movementStartPoints != null) {
      return;
    }

    _pushHistorySnapshot();
    final activeZone = state.zones.firstWhere(
      (z) => z.id == state.activeZoneId,
    );
    _movementZoneId = activeZone.id;
    _movementStartPoints = List<LatLng>.from(activeZone.points);
  }

  void _clearMovementSnapshot() {
    _movementZoneId = null;
    _movementStartPoints = null;
  }

  void setActiveNode(int index) {
    if (state.activeZoneId == null) return;
    final activeZone = state.zones.firstWhere(
      (z) => z.id == state.activeZoneId,
    );
    if (index < 0 || index >= activeZone.points.length) return;

    _captureMovementSnapshotIfNeeded();
    mapController?.animateCamera(
      CameraUpdate.newLatLng(activeZone.points[index]),
    );
    emit(state.copyWith(activeNodeIndex: index, isMovingPolygon: false));
  }

  void setActivePolygonMoving() {
    _captureMovementSnapshotIfNeeded();
    _lastCenter = getPolygonCenter;
    mapController?.animateCamera(CameraUpdate.newLatLng(_lastCenter!));
    emit(state.copyWith(isMovingPolygon: true, activeNodeIndex: null));
  }

  void confirmMove() {
    _flushPendingCameraMove();
    _lastCenter = null;
    _clearMovementSnapshot();
    emit(state.copyWith(activeNodeIndex: null, isMovingPolygon: false));
  }

  void cancelMove() {
    _cancelPendingCameraMove();
    if (_movementZoneId != null && _movementStartPoints != null) {
      final updatedZones = state.zones.map((z) {
        if (z.id == _movementZoneId) {
          return z.copyWith(points: List<LatLng>.from(_movementStartPoints!));
        }
        return z;
      }).toList();

      emit(
        state.copyWith(
          zones: updatedZones,
          activeNodeIndex: null,
          isMovingPolygon: false,
        ),
      );
    } else {
      emit(state.copyWith(activeNodeIndex: null, isMovingPolygon: false));
    }

    _lastCenter = null;
    _clearMovementSnapshot();
  }

  void deleteEdge() {
    if (state.activeZoneId == null || state.activeNodeIndex == null) return;
    final activeZone = state.zones.firstWhere(
      (z) => z.id == state.activeZoneId,
    );
    if (activeZone.points.length <= 3) return;

    _pushHistorySnapshot();
    final points = List<LatLng>.from(activeZone.points);
    points.removeAt(state.activeNodeIndex!);

    final updatedZone = activeZone.copyWith(points: points);
    final updatedZones = state.zones
        .map((z) => z.id == updatedZone.id ? updatedZone : z)
        .toList();

    emit(state.copyWith(zones: updatedZones, activeNodeIndex: null));
    _clearMovementSnapshot();
    _lastCenter = null;
  }

  void initializeZones(List<DeliveryZone> zones) {
    if (zones.isEmpty) return;

    final firstZoneId = zones.first.id;
    emit(
      state.copyWith(
        zones: zones
            .map((z) => z.copyWith(points: List<LatLng>.from(z.points)))
            .toList(),
        activeZoneId: firstZoneId,
        activeNodeIndex: null,
        isMovingPolygon: false,
      ),
    );
    _captureInitialSnapshotFromCurrentZones();
    _clearHistory();
    _clearMovementSnapshot();
    _lastCenter = null;
    if (mapController != null) {
      fitAllZones();
    } else {
      _fitAllAfterMapReady = true;
    }
  }

  void fitAllZones() {
    if (state.zones.isEmpty || mapController == null) return;

    double minLat = state.zones.first.points.first.latitude;
    double maxLat = minLat;
    double minLng = state.zones.first.points.first.longitude;
    double maxLng = minLng;

    for (final zone in state.zones) {
      for (final p in zone.points) {
        minLat = min(minLat, p.latitude);
        maxLat = max(maxLat, p.latitude);
        minLng = min(minLng, p.longitude);
        maxLng = max(maxLng, p.longitude);
      }
    }

    if (minLat == maxLat && minLng == maxLng) {
      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(minLat, minLng), 18.0),
      );
      return;
    }

    mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        60,
      ),
    );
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

    _pushHistorySnapshot();
    emit(
      state.copyWith(
        zones: [...state.zones, newZone],
        activeZoneId: id,
        activeNodeIndex: null,
        isMovingPolygon: false,
      ),
    );
    _clearMovementSnapshot();
    if (mapController != null && center.latitude != 0) {
      mapController?.animateCamera(CameraUpdate.newLatLng(center));
    }
  }

  void deleteZone(String id) {
    if (state.zones.length <= 1) return;

    _pushHistorySnapshot();
    final updatedZones = state.zones.where((z) => z.id != id).toList();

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
    _clearMovementSnapshot();
    _lastCenter = null;
  }

  void renameZone({required String id, required String name}) {
    final normalized = name.trim();
    if (normalized.isEmpty) return;

    final currentZone = state.zones.firstWhere(
      (z) => z.id == id,
      orElse: () => const DeliveryZone(
        id: '',
        name: '',
        color: Colors.transparent,
        points: [],
      ),
    );
    if (currentZone.id.isEmpty || currentZone.name == normalized) return;

    _pushHistorySnapshot();
    final updatedZones = state.zones.map((z) {
      if (z.id == id) {
        return z.copyWith(name: normalized);
      }
      return z;
    }).toList();

    emit(state.copyWith(zones: updatedZones));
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

    _clearMovementSnapshot();
    _lastCenter = null;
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

    _pushHistorySnapshot();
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
    } else {
      _undoStack.removeLast();
    }
  }

  void updatePointPosition(int index, LatLng newPos) {
    if (state.activeZoneId == null) return;
    final activeZone = state.zones.firstWhere(
      (z) => z.id == state.activeZoneId,
    );
    final points = List<LatLng>.from(activeZone.points);

    if (index >= 0 && index < points.length) {
      points[index] = newPos;
      final updatedZone = activeZone.copyWith(points: points);
      final updatedZones = state.zones
          .map((z) => z.id == updatedZone.id ? updatedZone : z)
          .toList();
      emit(state.copyWith(zones: updatedZones));
    }
  }

  List<DeliveryZone>? _initialZonesSnapshot;
  static const Duration _cameraMoveThrottle = Duration(milliseconds: 45);
  DateTime? _lastCameraMoveEmitAt;
  Timer? _cameraMoveTimer;
  LatLng? _pendingCameraTarget;
  bool _fitAllAfterMapReady = false;

  void _captureInitialSnapshotFromCurrentZones() {
    _initialZonesSnapshot = state.zones
        .map((z) => z.copyWith(points: List<LatLng>.from(z.points)))
        .toList();
  }

  bool get hasUnsavedChanges {
    final base = _initialZonesSnapshot;
    if (base == null) return false;

    if (base.length != state.zones.length) return true;
    for (int i = 0; i < base.length; i++) {
      final a = base[i];
      final b = state.zones[i];
      if (a.id != b.id ||
          a.name != b.name ||
          a.color != b.color ||
          a.points.length != b.points.length) {
        return true;
      }
      for (int j = 0; j < a.points.length; j++) {
        if (a.points[j].latitude != b.points[j].latitude ||
            a.points[j].longitude != b.points[j].longitude) {
          return true;
        }
      }
    }
    return false;
  }

  void onCameraMove(CameraPosition position) {
    currentLocation = position.target;

    if (state.activeZoneId == null) return;
    if (state.activeNodeIndex == null && !state.isMovingPolygon) return;

    _pendingCameraTarget = position.target;
    _scheduleThrottledCameraMoveApply();
  }

  void _scheduleThrottledCameraMoveApply() {
    final now = DateTime.now();
    final lastEmit = _lastCameraMoveEmitAt;

    if (lastEmit == null || now.difference(lastEmit) >= _cameraMoveThrottle) {
      _applyPendingCameraMove();
      return;
    }

    final remaining = _cameraMoveThrottle - now.difference(lastEmit);
    _cameraMoveTimer?.cancel();
    _cameraMoveTimer = Timer(remaining, _applyPendingCameraMove);
  }

  void _applyPendingCameraMove() {
    final target = _pendingCameraTarget;
    if (target == null || state.activeZoneId == null) return;

    if (state.activeNodeIndex != null) {
      updatePointPosition(state.activeNodeIndex!, target);
      _lastCameraMoveEmitAt = DateTime.now();
      _pendingCameraTarget = null;
      return;
    }

    if (state.isMovingPolygon && _lastCenter != null) {
      final dLat = target.latitude - _lastCenter!.latitude;
      final dLng = target.longitude - _lastCenter!.longitude;

      final activeZone = state.zones.firstWhere(
        (z) => z.id == state.activeZoneId,
      );
      final newPoints = activeZone.points
          .map((p) => LatLng(p.latitude + dLat, p.longitude + dLng))
          .toList();

      _lastCenter = target;
      final updatedZone = activeZone.copyWith(points: newPoints);
      final updatedZones = state.zones
          .map((z) => z.id == updatedZone.id ? updatedZone : z)
          .toList();
      emit(state.copyWith(zones: updatedZones));
      _lastCameraMoveEmitAt = DateTime.now();
    }

    _pendingCameraTarget = null;
  }

  void _flushPendingCameraMove() {
    _cameraMoveTimer?.cancel();
    _applyPendingCameraMove();
  }

  void _cancelPendingCameraMove() {
    _cameraMoveTimer?.cancel();
    _cameraMoveTimer = null;
    _pendingCameraTarget = null;
  }

  void onCameraIdle({LatLng? initialLocation}) {
    draggableController.hideRight();
    _flushPendingCameraMove();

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
    if (_initialZonesSnapshot == null && state.zones.isNotEmpty) {
      _captureInitialSnapshotFromCurrentZones();
      _clearHistory();
    }
  }

  final List<List<DeliveryZone>> _undoStack = [];
  final List<List<DeliveryZone>> _redoStack = [];

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  List<DeliveryZone> get initialZonesForDiscard {
    final source = _initialZonesSnapshot ?? state.zones;
    return _cloneZones(source);
  }

  List<DeliveryZone> _cloneZones(List<DeliveryZone> zones) {
    return zones
        .map((z) => z.copyWith(points: List<LatLng>.from(z.points)))
        .toList();
  }

  void _clearHistory() {
    _undoStack.clear();
    _redoStack.clear();
  }

  void _pushHistorySnapshot() {
    _undoStack.add(_cloneZones(state.zones));
    if (_undoStack.length > 60) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void _restoreZonesFromHistory(List<DeliveryZone> zones) {
    final activeId = zones.any((z) => z.id == state.activeZoneId)
        ? state.activeZoneId
        : (zones.isEmpty ? null : zones.first.id);

    emit(
      state.copyWith(
        zones: _cloneZones(zones),
        activeZoneId: activeId,
        activeNodeIndex: null,
        isMovingPolygon: false,
      ),
    );
    _cancelPendingCameraMove();
    _clearMovementSnapshot();
    _lastCenter = null;
  }

  void undoLastChange() {
    if (!canUndo) return;
    final previous = _undoStack.removeLast();
    _redoStack.add(_cloneZones(state.zones));
    _restoreZonesFromHistory(previous);
  }

  void redoLastChange() {
    if (!canRedo) return;
    final next = _redoStack.removeLast();
    _undoStack.add(_cloneZones(state.zones));
    _restoreZonesFromHistory(next);
  }

  void markCurrentAsSaved() {
    _captureInitialSnapshotFromCurrentZones();
    _clearHistory();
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
