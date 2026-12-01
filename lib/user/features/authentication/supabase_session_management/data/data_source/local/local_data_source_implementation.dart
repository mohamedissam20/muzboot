import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_abstraction.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  static const String refreshTokenKey = 'supabase_refresh_token_v1';

  final SecureStorageHelper secureStorageHelper;

  LocalDataSourceImplementation({required this.secureStorageHelper});

  @override
  Future<Either<Failure, String?>> getRefreshToken() async {
    final Either<Failure, bool> containsResult = await secureStorageHelper
        .containsKey(key: refreshTokenKey);
    if (containsResult.isLeft()) {
      return Left(
        containsResult.swap().getOrElse(
          () => throw StateError('Expected a secure-storage failure'),
        ),
      );
    }

    final bool containsToken = containsResult.getOrElse(
      () => throw StateError('Expected a secure-storage lookup result'),
    );
    if (!containsToken) return const Right(null);

    final Either<Failure, String> tokenResult = await secureStorageHelper
        .getData(key: refreshTokenKey);
    if (tokenResult.isLeft()) {
      return Left(
        tokenResult.swap().getOrElse(
          () => throw StateError('Expected a secure-storage read failure'),
        ),
      );
    }

    return Right(
      tokenResult.getOrElse(
        () => throw StateError('Expected a stored refresh token'),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> saveRefreshToken({
    required String refreshToken,
  }) => secureStorageHelper.saveData(key: refreshTokenKey, value: refreshToken);

  @override
  Future<Either<Failure, Unit>> removeRefreshToken() =>
      secureStorageHelper.removeData(key: refreshTokenKey);
}
