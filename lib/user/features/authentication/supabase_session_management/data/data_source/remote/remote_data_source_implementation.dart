import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/models/supabase_session_model.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SupabaseRestConfiguration configuration;

  RemoteDataSourceImplementation({
    required this.dioHelper,
    required this.configuration,
  });

  Map<String, String> headers() => {
    'apikey': configuration.publishableKey,
    'Content-Type': 'application/json',
  };

  @override
  Future<Either<Failure, SupabaseSessionEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/token',
          queryParameters: const {'grant_type': 'refresh_token'},
          data: {'refresh_token': refreshToken},
          accessToken: NoAccessToken(),
          options: Options(headers: headers()),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      return Left(
        responseResult.swap().getOrElse(
          () => throw StateError('Expected a session-refresh failure'),
        ),
      );
    }

    final Response<dynamic> response = responseResult.getOrElse(
      () => throw StateError('Expected a session-refresh response'),
    );
    try {
      final dynamic responseData = response.data;
      if (responseData is! Map<String, dynamic>) {
        throw FormatException('Supabase session response was not an object');
      }
      final SupabaseSessionModel sessionModel = SupabaseSessionModel.fromJson(
        responseData,
      );
      return Right(sessionModel.toEntity());
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Unit>> revokeCurrentSession({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/logout',
          queryParameters: const {'scope': 'local'},
          accessToken: SpecialAccessToken(accessToken),
          options: Options(headers: headers()),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      return Left(
        responseResult.swap().getOrElse(
          () => throw StateError('Expected a session-revocation failure'),
        ),
      );
    }

    return const Right(unit);
  }
}
