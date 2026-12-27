import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/location_coordinates_entity.dart';

import 'remote_data_source_abstraction.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  static const String userAgent = 'Muzboot/1.0';
  static DateTime? lastNominatimRequestAt;
  static Future<void> nominatimRequestQueue = Future<void>.value();

  final DioHelper dioHelper;

  RemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response>> getPlaceName({
    required LocationCoordinatesEntity currentLocation,
    required CancelToken cancelToken,
  }) async {
    if (!await waitForNominatimRequestSlot(cancelToken)) {
      return Left(cancelledRequestFailure('/reverse'));
    }

    return await dioHelper.get(
      url: "https://nominatim.openstreetmap.org/reverse",
      queryParameters: {
        'lat': currentLocation.latitude.toString(),
        'lon': currentLocation.longitude.toString(),
        'format': 'json',
      },
      options: Options(headers: {'User-Agent': userAgent}),
      jwt: JwtType.non,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    if (!await waitForNominatimRequestSlot(cancelToken)) {
      return Left(cancelledRequestFailure('/search'));
    }

    return await dioHelper.get(
      url: "https://nominatim.openstreetmap.org/search",
      queryParameters: {'q': searchText, 'format': 'json'},
      options: Options(headers: {'User-Agent': userAgent}),
      jwt: JwtType.non,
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
      jwt: JwtType.stored,
      queryParameters: {"updateMask.fieldPaths": fields},
      cancelToken: cancelToken,
    );
  }

  Future<bool> waitForNominatimRequestSlot(CancelToken cancelToken) async {
    final Completer<void> releaseQueue = Completer<void>();
    final Future<void> previousRequest = nominatimRequestQueue;
    nominatimRequestQueue = releaseQueue.future;

    await previousRequest;
    try {
      final DateTime? previousRequestAt = lastNominatimRequestAt;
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

      lastNominatimRequestAt = DateTime.now();
      return true;
    } finally {
      releaseQueue.complete();
    }
  }

  CancelledRequestFailure cancelledRequestFailure(String path) {
    return CancelledRequestFailure(
      message: 'Request to $path was cancelled while waiting for rate limit.',
      rawError: StateError(
        'Cancelled while waiting for the Nominatim rate limit.',
      ),
      stackTrace: StackTrace.current,
    );
  }
}
