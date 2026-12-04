import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'remote_data_source_abstraction.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  RemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response<dynamic>>> checkEmailExistence({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) => dioHelper.post<dynamic>(
    url:
        'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery',
    data: data,
    accessToken: NoAccessToken(),
    cancelToken: cancelToken,
  );
}
