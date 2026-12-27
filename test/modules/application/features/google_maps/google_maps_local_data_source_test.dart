import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/location_helper.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';
import 'package:shopping/user/modules/application/features/google_maps/data/data_source/local/local_data_source_implementation.dart';

void main() {
  test(
    'location permission delegates to the shared permission service',
    () async {
      final FakePermissionHandler permissionHandler = FakePermissionHandler(
        const Right(unit),
      );
      final LocalDataSourceImplementation localDataSource =
          LocalDataSourceImplementation(
            locationHelper: FakeLocationHelper(),
            permissionHandler: permissionHandler,
          );

      final Either<Failure, Unit> result = await localDataSource
          .requestLocationPermission();

      expect(result.isRight(), isTrue);
      expect(permissionHandler.requestedType, AppPermissionType.location);
    },
  );

  test(
    'location reads delegate to the shared device location helper',
    () async {
      final Position position = Position(
        longitude: 31.2,
        latitude: 30.1,
        timestamp: DateTime.utc(2026),
        accuracy: 4,
        altitude: 20,
        altitudeAccuracy: 1,
        heading: 0,
        headingAccuracy: 1,
        speed: 0,
        speedAccuracy: 1,
        isMocked: true,
      );
      final FakeLocationHelper locationHelper = FakeLocationHelper(
        Right(position),
      );
      final LocalDataSourceImplementation localDataSource =
          LocalDataSourceImplementation(
            locationHelper: locationHelper,
            permissionHandler: FakePermissionHandler(const Right(unit)),
          );

      final Either<Failure, Position> result = await localDataSource
          .getCurrentPosition();

      expect(
        result.getOrElse(() => throw StateError('expected a position')),
        position,
      );
      expect(locationHelper.positionCalls, 1);
    },
  );
}

class FakePermissionHandler implements PermissionHandlerService {
  final Either<Failure, Unit> result;
  AppPermissionType? requestedType;

  FakePermissionHandler(this.result);

  @override
  Future<Either<Failure, Unit>> requestPermission({
    required AppPermissionType type,
  }) async {
    requestedType = type;
    return result;
  }
}

class FakeLocationHelper implements LocationHelper {
  final Either<Failure, Position> result;
  int positionCalls = 0;

  FakeLocationHelper([
    this.result = const Left(UnknownFailure(message: 'not configured')),
  ]);

  @override
  Future<Either<Failure, Position>> getCurrentUserLocation() async {
    positionCalls++;
    return result;
  }
}
