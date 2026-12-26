import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/session_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/timeout_failures/timeout_failures.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failures.dart';

class RefreshTokenFailureMapper {
  static bool isRecoverableConnectionFailure(Failure failure) {
    return failure is SocketFailure || failure is NetworkTimeoutFailure;
  }

  static bool isTerminalRefreshFailure(Failure failure) {
    if (failure is RefreshTokenInvalidFailure ||
        failure is AccountAccessTerminatedFailure) {
      return true;
    }

    if (failure is CacheWriteFailure && failure.rawError is Map) {
      final Object? refreshFailure = failure.rawError['refreshFailure'];
      return refreshFailure is Failure &&
          isTerminalRefreshFailure(refreshFailure);
    }

    return false;
  }

  static bool isStoredTokenUnavailableFailure(Failure failure) {
    return failure is CacheKeyNotFoundFailure ||
        failure is CacheCorruptedFailure ||
        isTerminalRefreshFailure(failure);
  }
}
