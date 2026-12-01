import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

abstract class SupabaseSessionRepositoryAbstraction {
  Future<Either<Failure, Unit>> persistSession({
    required SupabaseSessionEntity session,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity?>> restoreSession({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> getValidSession({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> revokeUnpersistedSession({
    required SupabaseSessionEntity session,
  });

  Future<Either<Failure, SupabaseLogoutResultEntity>> logout({
    required CancelToken cancelToken,
  });
}
