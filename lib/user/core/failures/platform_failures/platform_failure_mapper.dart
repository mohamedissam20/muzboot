import 'package:flutter/services.dart';

import '../failure.dart';
import 'platform_failures.dart';

class PlatformFailureMapper {
  static Failure fromPlatformException(
    PlatformException error,
    StackTrace? stackTrace,
  ) {
    return NativeChannelFailure(
      message: error.message ?? 'A platform operation failed',
      rawError: error,
      stackTrace: stackTrace,
    );
  }

  static Failure fromMissingPluginException(
    MissingPluginException error,
    StackTrace? stackTrace,
  ) {
    return MissingPluginFailure(rawError: error, stackTrace: stackTrace);
  }
}
