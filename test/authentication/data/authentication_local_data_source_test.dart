import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/modules/authentication/data/data_source/local/authentication_local_data_source_implementation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late RecordingSecureStorageHelper secureStorageHelper;
  late AuthenticationLocalDataSourceImplementation dataSource;

  setUp(() {
    secureStorageHelper = RecordingSecureStorageHelper();
    dataSource = AuthenticationLocalDataSourceImplementation(
      secureStorageHelper: secureStorageHelper,
    );
  });

  test('reads the Authentication-owned access token key', () async {
    secureStorageHelper.values['access_token'] = 'access-1';

    final Either<Failure, String> result = await dataSource
        .getAccessTokenPreference();

    expect(result, const Right('access-1'));
    expect(secureStorageHelper.calls, <String>['get:access_token']);
  });

  test('preserves secure-storage read failures', () async {
    final CacheReadFailure failure = CacheReadFailure(
      message: 'secure storage is unavailable',
      rawError: StateError('read failure'),
      stackTrace: StackTrace.current,
    );
    secureStorageHelper.failures['get:access_token'] = failure;

    final Either<Failure, String> result = await dataSource
        .getAccessTokenPreference();

    expect(
      result.swap().getOrElse(() => throw StateError('Expected failure')),
      same(failure),
    );
  });
}

class RecordingSecureStorageHelper extends SecureStorageHelper {
  RecordingSecureStorageHelper()
    : super(flutterSecureStorage: const FlutterSecureStorage());

  final Map<String, String> values = <String, String>{};
  final List<String> calls = <String>[];
  final Map<String, Failure> failures = <String, Failure>{};

  @override
  Future<Either<Failure, String>> getData({required String key}) async {
    calls.add('get:$key');
    final Failure? failure = failures['get:$key'];
    if (failure != null) {
      return Left(failure);
    }
    final String? value = values[key];
    if (value == null) {
      return Left(
        CacheKeyNotFoundFailure(
          key: key,
          rawError: StateError('No test token is stored under $key'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    return Right(value);
  }
}
