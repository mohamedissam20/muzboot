import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'remote_data_source_abstraction.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  RemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response>> setPin({
    required Map<String, dynamic> data,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return dioHelper.patch(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId',
      data: data,
      accessToken: UserAccessToken(),
      queryParameters: <String, dynamic>{
        'updateMask.fieldPaths': UserModel.pinEndPoint,
      },
      cancelToken: cancelToken,
    );
  }
}
