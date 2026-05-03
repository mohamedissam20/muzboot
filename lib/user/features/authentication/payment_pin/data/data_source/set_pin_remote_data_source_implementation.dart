import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/data_source/set_pin_remote_data_source_abstraction.dart';

class SetPinRemoteDataSourceImplementation
    implements SetPinRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  SetPinRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response>> setPin({
    required Map<String, dynamic> data,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.patch(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
      data: data,
      accessToken: UserAccessToken(),
      queryParameters: {"updateMask.fieldPaths": UserModel.pinEndPoint},
      cancelToken: cancelToken,
    );
  }
}
