import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/local/location_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'remote_data_source_abstraction.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  static const String _userAgent = 'Muzboot/1.0';
  static DateTime? _lastNominatimRequestAt;
  static Future<void> _nominatimRequestQueue = Future<void>.value();

  final DioHelper dioHelper;
  final LocationHelper locationHelper;

  RemoteDataSourceImplementation({
    required this.dioHelper,
    required this.locationHelper,
  });

  @override
  Future<Either<Failure, Response>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async {
    if (!await _waitForNominatimRequestSlot(cancelToken)) {
      return Left(_cancelledRequestFailure('/reverse'));
    }

    return await dioHelper.get(
      url: "https://nominatim.openstreetmap.org/reverse",
      queryParameters: {
        'lat': currentLocation.latitude.toString(),
        'lon': currentLocation.longitude.toString(),
        'format': 'json',
      },
      options: Options(headers: {'User-Agent': _userAgent}),
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    if (!await _waitForNominatimRequestSlot(cancelToken)) {
      return Left(_cancelledRequestFailure('/search'));
    }

    return await dioHelper.get(
      url: "https://nominatim.openstreetmap.org/search",
      queryParameters: {'q': searchText, 'format': 'json'},
      options: Options(headers: {'User-Agent': _userAgent}),
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> updateLocation({
    required String userId,
    required Map<String, dynamic> data,
    required List<String> fields,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.patch(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
      data: data,
      accessToken: UserAccessToken(),
      queryParameters: {"updateMask.fieldPaths": fields},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Position>> getCurrentPosition() async {
    return await locationHelper.getCurrentUserLocation();
  }

  Future<bool> _waitForNominatimRequestSlot(CancelToken cancelToken) async {
    final Completer<void> releaseQueue = Completer<void>();
    final Future<void> previousRequest = _nominatimRequestQueue;
    _nominatimRequestQueue = releaseQueue.future;

    await previousRequest;
    try {
      final DateTime? previousRequestAt = _lastNominatimRequestAt;
      if (previousRequestAt != null) {
        final Duration timeSincePreviousRequest = DateTime.now().difference(
          previousRequestAt,
        );
        final Duration remainingDelay =
            const Duration(seconds: 1) - timeSincePreviousRequest;
        if (remainingDelay > Duration.zero) {
          await Future<void>.delayed(remainingDelay);
        }
      }

      if (cancelToken.isCancelled) return false;

      _lastNominatimRequestAt = DateTime.now();
      return true;
    } finally {
      releaseQueue.complete();
    }
  }

  CancelledRequestFailure _cancelledRequestFailure(String path) {
    return CancelledRequestFailure(
      message: 'Request to $path was cancelled while waiting for rate limit.',
      rawError: StateError(
        'Cancelled while waiting for the Nominatim rate limit.',
      ),
      stackTrace: StackTrace.current,
    );
  }
}
