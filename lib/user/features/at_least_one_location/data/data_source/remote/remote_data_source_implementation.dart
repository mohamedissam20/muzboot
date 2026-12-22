import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'remote_data_source_abstraction.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  RemoteDataSourceImplementation({required this.dioHelper});

  String get userProfileUrl =>
      '${ServerEndPoints.supabaseBaseUrl}/functions/v1/user-profile';

  @override
  Future<Either<Failure, Response>> saveLocation({
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  }) {
    return dioHelper.post(
      url: userProfileUrl,
      data: <String, dynamic>{
        'action': 'save_location',
        'latitude': latitude,
        'longitude': longitude,
        'name': name,
        'written': written,
      },
      jwt: JwtType.stored,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> skipLocation({
    required CancelToken cancelToken,
  }) {
    return dioHelper.post(
      url: userProfileUrl,
      data: <String, dynamic>{'action': 'skip_location'},
      jwt: JwtType.stored,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }
}
