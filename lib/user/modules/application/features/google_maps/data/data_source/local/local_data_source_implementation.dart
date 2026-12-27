import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/location_helper.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';

import 'local_data_source_abstraction.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  final LocationHelper locationHelper;
  final PermissionHandlerService permissionHandler;

  LocalDataSourceImplementation({
    required this.locationHelper,
    required this.permissionHandler,
  });

  @override
  Future<Either<Failure, Unit>> requestLocationPermission() {
    return permissionHandler.requestPermission(
      type: AppPermissionType.location,
    );
  }

  @override
  Future<Either<Failure, Position>> getCurrentPosition() {
    return locationHelper.getCurrentUserLocation();
  }
}
