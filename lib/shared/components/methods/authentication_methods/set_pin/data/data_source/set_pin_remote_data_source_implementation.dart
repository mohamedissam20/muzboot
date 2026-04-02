import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/set_pin/data/data_source/set_pin_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/set_pin/network/set_pin_helper.dart';

class SetPinRemoteDataSourceImplementation
    implements SetPinRemoteDataSourceAbstraction {
  final SetPinHelper setPinHelper;

  SetPinRemoteDataSourceImplementation({required this.setPinHelper});

  @override
  Future<Unit> setPin({
    required String accessToken,
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await setPinHelper.setPin(
      accessToken: accessToken,
      pin: pin,
      userId: userId,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
