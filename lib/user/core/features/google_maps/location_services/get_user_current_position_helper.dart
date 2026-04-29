import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';
import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'location_helper.dart';

class GetUserCurrentPositionHelper {
  final PermissionHandlerService permissionHandler;
  final LocationHelper locationHelper;
  GetUserCurrentPositionHelper({
    required this.permissionHandler,
    required this.locationHelper,
  });

  Future<Either<AppError, Position>>
  theMainMethodForGettingUserCurrentPosition() async {
    final Either<AppError, Unit> grantedResult = await permissionHandler
        .requestPermission(type: AppPermissionType.location);

    return await grantedResult.fold((AppError failure) => Left(failure), (
      _,
    ) async {
      final Either<AppError, Position> currentPositionResult =
          await locationHelper.getCurrentUserLocation();
      return currentPositionResult.fold(
        (AppError failure) => Left(failure),
        (Position position) => Right(position),
      );
    });
  }
}
