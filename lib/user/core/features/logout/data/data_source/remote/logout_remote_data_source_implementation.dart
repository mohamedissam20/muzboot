import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/logout/data/data_source/remote/logout_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class LogoutRemoteDataSourceImplementation
    implements LogoutRemoteDataSourceAbstraction {
  static const String authenticationPath = '/auth/v1';

  final DioHelper dioHelper;

  const LogoutRemoteDataSourceImplementation({required this.dioHelper});

  String get authenticationUrl =>
      '${ServerEndPoints.supabaseBaseUrl}$authenticationPath';

  @override
  Future<Either<Failure, Unit>> logout({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> logoutResult = await dioHelper.post(
      url: '$authenticationUrl/logout',
      queryParameters: <String, dynamic>{'scope': 'local'},
      jwt: JwtType.stored,
      apiKey: ApiKeyType.stored,
      options: Options(
        extra: <String, Object?>{DioHelper.refreshSessionRequestExtraKey: true},
      ),
      cancelToken: cancelToken,
    );
    if (logoutResult.isLeft()) {
      final Failure failure = logoutResult.swap().getOrElse(
        () => throw StateError('Expected a remote logout failure'),
      );
      return Left(failure);
    }

    return const Right(unit);
  }
}
