import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_user_current_position/data/data_source/get_user_current_position_remote_data_source_abstraction.dart';
import 'package:shopping/shared/services/location_services/get_user_current_position_helper.dart';

class GetUserCurrentPositionRemoteDataSourceImplementation
    implements GetUserCurrentPositionRemoteDataSourceAbstraction {
  final GetUserCurrentPositionHelper getUserCurrentPositionHelper;

  GetUserCurrentPositionRemoteDataSourceImplementation({
    required this.getUserCurrentPositionHelper,
  });

  @override
  Future<Position> getUserCurrentPosition() async {
    final Either<Failure, Position> result = await getUserCurrentPositionHelper
        .theMainMethodForGettingUserCurrentPosition();

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Position position) => position,
    );
  }
}
