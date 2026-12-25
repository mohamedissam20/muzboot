import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/modules/application/data/data_source/remote/application_remote_data_source_abstraction.dart';

class ApplicationRemoteDataSourceImplementation
    implements ApplicationRemoteDataSourceAbstraction {
  static const String authenticationPath = '/auth/v1';

  final DioHelper dioHelper;

  const ApplicationRemoteDataSourceImplementation({required this.dioHelper});

  String get authenticationUrl =>
      '${ServerEndPoints.supabaseBaseUrl}$authenticationPath';

  @override
  Future<Either<Failure, Response>> getUserProfile({
    required CancelToken cancelToken,
  }) {
    final String userProfileEndPoint = ServerEndPoints.userProfileEndPoint
        .trim();
    if (userProfileEndPoint.isEmpty) {
      return Future<Either<Failure, Response>>.value(
        Left(
          UnknownFailure(
            message: 'The user profile endpoint has not been configured yet.',
            rawError: StateError(
              'ServerEndPoints.userProfileEndPoint is empty',
            ),
            stackTrace: StackTrace.current,
          ),
        ),
      );
    }

    return dioHelper.get(
      url: userProfileEndPoint,
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> logout({required CancelToken cancelToken}) {
    return dioHelper.post(
      url: '$authenticationUrl/logout',
      queryParameters: <String, dynamic>{'scope': 'local'},
      jwt: JwtType.stored,
      apiKey: ApiKeyType.stored,
      options: Options(
        extra: <String, Object?>{DioHelper.refreshSessionRequestExtraKey: true},
      ),
      cancelToken: cancelToken,
    );
  }
}
