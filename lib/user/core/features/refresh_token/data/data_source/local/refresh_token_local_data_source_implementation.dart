import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/shared_secure_storage_methods.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/local/refresh_token_local_data_source_abstraction.dart';

class RefreshTokenLocalDataSourceImplementation
    implements RefreshTokenLocalDataSourceAbstraction {
  final SecureStorageHelper secureStorageHelper;

  const RefreshTokenLocalDataSourceImplementation({
    required this.secureStorageHelper,
  });

  @override
  Future<Either<Failure, String>> getRememberedRefreshToken() {
    return secureStorageHelper.getRememberedRefreshToken();
  }

  @override
  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  }) {
    return secureStorageHelper.saveRememberedRefreshToken(
      refreshToken: refreshToken,
    );
  }

  @override
  Future<Either<Failure, Unit>> removeRememberedRefreshToken() {
    return secureStorageHelper.removeRememberedRefreshToken();
  }
}
