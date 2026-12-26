import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/features/basic_info/data/data_source/remote/remote_data_source_implementation.dart'
    as basic_info;
import 'package:shopping/user/modules/application/features/at_least_one_location/data/data_source/remote/remote_data_source_implementation.dart'
    as at_least_one_location;
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_implementation.dart'
    as user_profile;
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';

void main() {
  late UserProfileDioHelperFake dioHelper;
  late basic_info.RemoteDataSourceImplementation basicInfoDataSource;
  late at_least_one_location.RemoteDataSourceImplementation
  atLeastOneLocationDataSource;
  late user_profile.RemoteDataSourceImplementation userProfileDataSource;

  setUp(() {
    dioHelper = UserProfileDioHelperFake();
    basicInfoDataSource = basic_info.RemoteDataSourceImplementation(
      dioHelper: dioHelper,
    );
    atLeastOneLocationDataSource =
        at_least_one_location.RemoteDataSourceImplementation(
          dioHelper: dioHelper,
        );
    userProfileDataSource = user_profile.RemoteDataSourceImplementation(
      dioHelper: dioHelper,
    );
  });

  tearDown(() => dioHelper.dio.close(force: true));

  test(
    'sends profile actions through the authenticated profile function',
    () async {
      final CancelToken cancelToken = CancelToken();

      await basicInfoDataSource.saveBasicInfo(
        firstname: 'Ada',
        lastname: 'Lovelace',
        age: 36,
        gender: 'female',
        cancelToken: cancelToken,
      );
      await atLeastOneLocationDataSource.saveLocation(
        latitude: 30.1,
        longitude: 31.2,
        name: 'Home',
        written: 'Cairo, Egypt',
        cancelToken: cancelToken,
      );
      await atLeastOneLocationDataSource.skipLocation(cancelToken: cancelToken);
      await userProfileDataSource.getUserProfile(cancelToken: cancelToken);

      expect(dioHelper.requests, hasLength(4));
      expect(
        dioHelper.requests.map(
          (UserProfileRequestRecord request) => request.data,
        ),
        <Map<String, Object?>>[
          <String, Object?>{
            'action': 'save_basic_info',
            'firstname': 'Ada',
            'lastname': 'Lovelace',
            'age': 36,
            'gender': 'female',
          },
          <String, Object?>{
            'action': 'save_location',
            'latitude': 30.1,
            'longitude': 31.2,
            'name': 'Home',
            'written': 'Cairo, Egypt',
          },
          <String, Object?>{'action': 'skip_location'},
          <String, Object?>{'action': 'get_profile'},
        ],
      );

      for (final UserProfileRequestRecord request in dioHelper.requests) {
        expect(request.url, basicInfoDataSource.userProfileUrl);
        expect(request.jwt, JwtType.stored);
        expect(request.apiKey, ApiKeyType.stored);
        expect(request.cancelToken, same(cancelToken));
      }
    },
  );
}

class UserProfileRequestRecord {
  final String url;
  final Object? data;
  final JwtType jwt;
  final ApiKeyType? apiKey;
  final CancelToken? cancelToken;

  const UserProfileRequestRecord({
    required this.url,
    required this.data,
    required this.jwt,
    required this.apiKey,
    required this.cancelToken,
  });
}

class UserProfileDioHelperFake extends DioHelper {
  final List<UserProfileRequestRecord> requests = <UserProfileRequestRecord>[];

  UserProfileDioHelperFake() : super(dio: Dio());

  @override
  Future<Either<Failure, Response<T>>> post<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required JwtType jwt,
    ApiKeyType? apiKey,
    String? token,
    Map<String, String>? apiKeyMap,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    requests.add(
      UserProfileRequestRecord(
        url: url,
        data: data,
        jwt: jwt,
        apiKey: apiKey,
        cancelToken: cancelToken,
      ),
    );
    return Right<Failure, Response<T>>(
      Response<T>(requestOptions: RequestOptions(path: url)),
    );
  }
}
