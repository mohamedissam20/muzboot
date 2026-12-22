import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/remote/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/data/mappers/refresh_token_provider_failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class RefreshTokenRemoteDataSourceImplementation
    implements RefreshTokenRemoteDataSourceAbstraction {
  static const String authenticationPath = '/auth/v1';
  static const String refreshGrantType = 'refresh_token';

  final DioHelper dioHelper;

  const RefreshTokenRemoteDataSourceImplementation({required this.dioHelper});

  String get authenticationUrl =>
      '${ServerEndPoints.supabaseBaseUrl}$authenticationPath';

  @override
  Future<Either<Failure, Response>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.post(
      url: '$authenticationUrl/token',
      data: <String, dynamic>{'refresh_token': refreshToken},
      queryParameters: <String, dynamic>{'grant_type': refreshGrantType},
      jwt: JwtType.non,
      apiKey: ApiKeyType.stored,
      options: Options(
        extra: <String, Object?>{DioHelper.refreshSessionRequestExtraKey: true},
      ),
      cancelToken: cancelToken,
    );
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a refresh-session failure'),
      );
      return Left(RefreshTokenProviderFailureMapper.fromFailure(failure));
    }

    return Right(
      result.getOrElse(
        () => throw StateError('Expected a refresh-session response'),
      ),
    );
  }
}
