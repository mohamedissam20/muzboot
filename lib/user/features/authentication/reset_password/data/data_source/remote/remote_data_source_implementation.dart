import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';

import 'remote_data_source_abstraction.dart';

class RemoteDataSourceImplementation extends RemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  RemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response>> sendResetPasswordEmail({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) {
    return dioHelper.post(
      url: 'https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode',
      data: data,
      queryParameters: {'key': SecureApiKeys.wepApiKey},
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }
}
