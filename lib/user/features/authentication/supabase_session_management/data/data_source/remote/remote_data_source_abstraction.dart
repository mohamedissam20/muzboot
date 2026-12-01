import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, SupabaseSessionEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> revokeCurrentSession({
    required String accessToken,
    required CancelToken cancelToken,
  });
}
