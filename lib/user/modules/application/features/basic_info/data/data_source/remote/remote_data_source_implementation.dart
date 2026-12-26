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
  Future<Either<Failure, Response>> saveBasicInfo({
    required String firstname,
    required String lastname,
    required int age,
    required String gender,
    required CancelToken cancelToken,
  }) {
    return dioHelper.post(
      url: userProfileUrl,
      data: <String, dynamic>{
        'action': 'save_basic_info',
        'firstname': firstname,
        'lastname': lastname,
        'age': age,
        'gender': gender,
      },
      jwt: JwtType.stored,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }
}
