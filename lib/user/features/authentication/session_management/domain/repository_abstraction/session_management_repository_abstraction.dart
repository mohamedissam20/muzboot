import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/invalid_session_cleanup_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_refresh_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';

abstract class SessionManagementRepositoryAbstraction {
  Future<Either<Failure, Unit>> persistSession({
    required bool rememberMe,
    required String refreshToken,
    required String accessToken,
  });

  Future<Either<Failure, SessionRefreshResultEntity>> refreshCurrentSession({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SessionRefreshResultEntity>> refreshRememberedSession({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SessionStatusEntity>> getSessionStatus();

  Future<Either<Failure, Unit>> activateSavedAccount();

  Future<RemoveSavedAccountResultEntity> removeSavedAccount();

  Future<InvalidSessionCleanupResultEntity> clearInvalidSession();

  Future<Either<Failure, SessionLogoutResultEntity>> logout();
}
