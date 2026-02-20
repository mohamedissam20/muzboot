import 'package:shopping/shared/permission_handler/permission_handler.dart';
import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'location_helper.dart';

class GetUserCurrentPositionHelper{
  final PermissionHandlerService permissionHandler;
  final LocationHelper locationHelper;
  GetUserCurrentPositionHelper({required this.permissionHandler,required this.locationHelper});

  Future<Either<Failure, Position>> theMainMethodForGettingUserCurrentPosition() async {
    final Either<Failure, Unit> grantedResult = await permissionHandler.requestPermission(
      type: AppPermissionType.location,
    );

    return await grantedResult.fold(
          (Failure failure) => Left(failure),
          (_) async {
            final Either<Failure, Position> currentPositionResult = await locationHelper.getCurrentUserLocation();
            return currentPositionResult.fold(
                  (Failure failure) => Left(failure),
                  (Position position) => Right(position),
            );
      },
    );
  }
}