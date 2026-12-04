import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/core/features/user_profile/data/models/completed_user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/uploaded_avatar_model.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

void main() {
  group('Supabase profile REST data source', () {
    test('empty profile query represents a new user', () async {
      final RecordingProfileAdapter adapter = RecordingProfileAdapter(
        responseBody: <dynamic>[],
      );
      final RemoteDataSourceImplementation dataSource = createProfileDataSource(
        adapter,
      );

      final Either<Failure, UserProfileEntity?> result = await dataSource
          .getMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => testProfileEntity()), isNull);
      expect(adapter.requests.single.queryParameters['id'], 'eq.user-test');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer synthetic-access-token',
      );
    });

    test('duplicate profile rows are rejected as malformed response', () async {
      final RecordingProfileAdapter adapter = RecordingProfileAdapter(
        responseBody: <dynamic>[validProfileRow(), validProfileRow()],
      );
      final RemoteDataSourceImplementation dataSource = createProfileDataSource(
        adapter,
      );

      final Either<Failure, UserProfileEntity?> result = await dataSource
          .getMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<InvalidResponseFailure>(),
      );
    });

    test('invalid profile fields are rejected', () async {
      final RecordingProfileAdapter adapter = RecordingProfileAdapter(
        responseBody: <dynamic>[
          <String, dynamic>{'id': 'user-test', 'full_name': '   '},
        ],
      );
      final RemoteDataSourceImplementation dataSource = createProfileDataSource(
        adapter,
      );

      final Either<Failure, UserProfileEntity?> result = await dataSource
          .getMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
    });

    test('duplicate Home rows are rejected', () async {
      final RecordingProfileAdapter adapter = RecordingProfileAdapter(
        responseBody: <dynamic>[validHomeRow(), validHomeRow()],
      );
      final RemoteDataSourceImplementation dataSource = createProfileDataSource(
        adapter,
      );

      final Either<Failure, UserLocationEntity?> result = await dataSource
          .getHomeLocation(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<InvalidResponseFailure>(),
      );
    });

    test(
      'Home response must belong to the requested user and be named Home',
      () async {
        final RecordingProfileAdapter adapter = RecordingProfileAdapter(
          responseBody: <dynamic>[
            <String, dynamic>{...validHomeRow(), 'user_id': 'other-user'},
          ],
        );
        final RemoteDataSourceImplementation dataSource =
            createProfileDataSource(adapter);

        final Either<Failure, UserLocationEntity?> result = await dataSource
            .getHomeLocation(
              userId: 'user-test',
              accessToken: 'synthetic-access-token',
              cancelToken: CancelToken(),
            );

        expect(result.isLeft(), isTrue);
      },
    );

    test('profile authorization failure maps to expired session', () async {
      final RecordingProfileAdapter adapter = RecordingProfileAdapter(
        responseStatusCode: 401,
        responseBody: <String, dynamic>{'message': 'unauthorized'},
      );
      final RemoteDataSourceImplementation dataSource = createProfileDataSource(
        adapter,
      );

      final Either<Failure, UserProfileEntity?> result = await dataSource
          .getMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<SessionExpiredFailure>(),
      );
    });

    test('profile completion validates and maps the RPC response', () async {
      final RecordingProfileAdapter adapter = RecordingProfileAdapter(
        responseBody: validCompletedProfile(),
      );
      final RemoteDataSourceImplementation dataSource = createProfileDataSource(
        adapter,
      );

      final Either<Failure, CompletedUserProfileModel> result = await dataSource
          .completeMyProfile(
            fullName: 'Test User',
            imageLink: null,
            latitude: 30.1,
            longitude: 31.2,
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(
        adapter.requests.single.uri.path,
        endsWith('/rest/v1/rpc/complete_my_profile'),
      );
      expect(
        (result
                .getOrElse(() => throw StateError('Expected profile'))
                .toEntity())
            .homeLocation
            .name,
        'Home',
      );
    });

    test('malformed profile completion RPC response is rejected', () async {
      final RecordingProfileAdapter adapter = RecordingProfileAdapter(
        responseBody: <String, dynamic>{'user': <String, dynamic>{}},
      );
      final RemoteDataSourceImplementation dataSource = createProfileDataSource(
        adapter,
      );

      final Either<Failure, CompletedUserProfileModel> result = await dataSource
          .completeMyProfile(
            fullName: 'Test User',
            imageLink: null,
            latitude: 30.1,
            longitude: 31.2,
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<InvalidResponseFailure>(),
      );
    });

    test(
      'avatar upload uses private authenticated request and returns public URL',
      () async {
        final RecordingProfileAdapter adapter = RecordingProfileAdapter();
        final RemoteDataSourceImplementation dataSource =
            createProfileDataSource(adapter);

        final Either<Failure, UploadedAvatarModel> result = await dataSource
            .uploadAvatar(
              userId: 'user-test',
              imageBytes: Uint8List.fromList(<int>[1, 2, 3]),
              mimeType: 'image/webp',
              extension: 'webp',
              accessToken: 'synthetic-access-token',
              cancelToken: CancelToken(),
            );

        expect(result.isRight(), isTrue);
        expect(adapter.requests.single.method, 'POST');
        expect(adapter.requests.single.headers['Content-Type'], 'image/webp');
        expect(
          adapter.requests.single.headers['Authorization'],
          'Bearer synthetic-access-token',
        );
        expect(adapter.requests.single.headers['x-upsert'], 'false');
        expect(
          result
              .getOrElse(() => throw StateError('Expected upload metadata'))
              .publicUrl,
          startsWith(
            'https://project.example.invalid/storage/v1/object/public/avatars/user-test/',
          ),
        );
      },
    );
  });
}

RemoteDataSourceImplementation createProfileDataSource(
  RecordingProfileAdapter adapter,
) {
  final Dio dio = Dio()..httpClientAdapter = adapter;
  return RemoteDataSourceImplementation(
    dioHelper: DioHelper(dio: dio),
    configuration: const SupabaseRestConfiguration(
      projectUrl: 'https://project.example.invalid',
      publishableKey: 'synthetic-publishable-key',
    ),
  );
}

UserProfileEntity testProfileEntity() => const UserProfileEntity(
  id: 'user-test',
  fullName: 'Test User',
  imageLink: null,
);

Map<String, dynamic> validProfileRow() => <String, dynamic>{
  'id': 'user-test',
  'full_name': 'Test User',
  'image_link': null,
};

Map<String, dynamic> validHomeRow() => <String, dynamic>{
  'id': 'home-test',
  'user_id': 'user-test',
  'name': 'Home',
  'latitude': 30.1,
  'longitude': 31.2,
};

Map<String, dynamic> validCompletedProfile() => <String, dynamic>{
  'user': validProfileRow(),
  'home': validHomeRow(),
};

class RecordingProfileAdapter implements HttpClientAdapter {
  RecordingProfileAdapter({this.responseStatusCode = 200, dynamic responseBody})
    : responseBody = responseBody ?? <String, dynamic>{};

  int responseStatusCode;
  dynamic responseBody;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      responseStatusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
