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
import 'package:shopping/user/features/authentication/account_access/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

void main() {
  group('Supabase Auth REST data source', () {
    test(
      'email signup detects an existing identity in a successful response',
      () async {
        final RecordingAuthAdapter adapter = RecordingAuthAdapter(
          responseBody: <String, dynamic>{
            'user': <String, dynamic>{'identities': <dynamic>[]},
          },
        );
        final RemoteDataSourceImplementation dataSource = createDataSource(
          adapter,
        );

        final Either<Failure, Unit> result = await dataSource.signUpWithEmail(
          email: 'test@example.invalid',
          password: 'synthetic-password',
          cancelToken: CancelToken(),
        );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected duplicate')),
          isA<EmailAlreadyInUseFailure>(),
        );
        expect(adapter.requests.single.uri.path, endsWith('/auth/v1/signup'));
      },
    );

    test(
      'new phone signup includes create flag and country metadata',
      () async {
        final RecordingAuthAdapter adapter = RecordingAuthAdapter();
        final RemoteDataSourceImplementation dataSource = createDataSource(
          adapter,
        );

        final Either<Failure, Unit> result = await dataSource.requestPhoneOtp(
          phone: '+15555550123',
          createUser: true,
          countryCode: '+1',
          countryKey: 'US',
          cancelToken: CancelToken(),
        );

        expect(result.isRight(), isTrue);
        expect(readRequestBody(adapter.requests.single), <String, dynamic>{
          'phone': '+15555550123',
          'create_user': true,
          'data': <String, dynamic>{'country_code': '+1', 'country_key': 'US'},
        });
      },
    );

    test('phone login request does not send signup metadata', () async {
      final RecordingAuthAdapter adapter = RecordingAuthAdapter();
      final RemoteDataSourceImplementation dataSource = createDataSource(
        adapter,
      );

      final Either<Failure, Unit> result = await dataSource.requestPhoneOtp(
        phone: '+15555550123',
        createUser: false,
        countryCode: '+1',
        countryKey: 'US',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(readRequestBody(adapter.requests.single), <String, dynamic>{
        'phone': '+15555550123',
        'create_user': false,
      });
    });

    test(
      'verification maps all challenge purposes to their REST payloads',
      () async {
        final RecordingAuthAdapter adapter = RecordingAuthAdapter();
        final RemoteDataSourceImplementation dataSource = createDataSource(
          adapter,
        );
        final List<VerificationChallengeEntity> challenges =
            <VerificationChallengeEntity>[
              const VerificationChallengeEntity(
                recipient: 'test@example.invalid',
                purpose: VerificationPurpose.emailSignUp,
                countryCode: null,
                countryKey: null,
              ),
              const VerificationChallengeEntity(
                recipient: '+15555550123',
                purpose: VerificationPurpose.phoneAccess,
                countryCode: '+1',
                countryKey: 'US',
              ),
              const VerificationChallengeEntity(
                recipient: 'test@example.invalid',
                purpose: VerificationPurpose.passwordRecovery,
                countryCode: null,
                countryKey: null,
              ),
            ];
        final List<Map<String, dynamic>> expectedBodies =
            <Map<String, dynamic>>[
              <String, dynamic>{
                'type': 'signup',
                'token': '123456',
                'email': 'test@example.invalid',
              },
              <String, dynamic>{
                'type': 'sms',
                'token': '123456',
                'phone': '+15555550123',
              },
              <String, dynamic>{
                'type': 'recovery',
                'token': '123456',
                'email': 'test@example.invalid',
              },
            ];

        for (
          int challengeIndex = 0;
          challengeIndex < challenges.length;
          challengeIndex++
        ) {
          adapter.responseBody = validSessionJson();
          final Either<Failure, SupabaseSessionEntity> result = await dataSource
              .verifyCode(
                challenge: challenges[challengeIndex],
                code: '123456',
                cancelToken: CancelToken(),
              );
          expect(result.isRight(), isTrue);
          expect(
            readRequestBody(adapter.requests[challengeIndex]),
            expectedBodies[challengeIndex],
          );
        }
      },
    );

    test('resend selects signup, SMS, and recovery endpoints', () async {
      final RecordingAuthAdapter adapter = RecordingAuthAdapter();
      final RemoteDataSourceImplementation dataSource = createDataSource(
        adapter,
      );
      final List<VerificationChallengeEntity> challenges =
          <VerificationChallengeEntity>[
            const VerificationChallengeEntity(
              recipient: 'test@example.invalid',
              purpose: VerificationPurpose.emailSignUp,
              countryCode: null,
              countryKey: null,
            ),
            const VerificationChallengeEntity(
              recipient: '+15555550123',
              purpose: VerificationPurpose.phoneAccess,
              countryCode: '+1',
              countryKey: 'US',
            ),
            const VerificationChallengeEntity(
              recipient: 'test@example.invalid',
              purpose: VerificationPurpose.passwordRecovery,
              countryCode: null,
              countryKey: null,
            ),
          ];

      for (final VerificationChallengeEntity challenge in challenges) {
        final Either<Failure, Unit> result = await dataSource.resendCode(
          challenge: challenge,
          cancelToken: CancelToken(),
        );
        expect(result.isRight(), isTrue);
      }

      expect(adapter.requests[0].uri.path, endsWith('/auth/v1/resend'));
      expect(readRequestBody(adapter.requests[0]), <String, dynamic>{
        'type': 'signup',
        'email': 'test@example.invalid',
      });
      expect(adapter.requests[1].uri.path, endsWith('/auth/v1/resend'));
      expect(readRequestBody(adapter.requests[1]), <String, dynamic>{
        'type': 'sms',
        'phone': '+15555550123',
      });
      expect(adapter.requests[2].uri.path, endsWith('/auth/v1/recover'));
      expect(readRequestBody(adapter.requests[2]), <String, dynamic>{
        'email': 'test@example.invalid',
      });
    });

    test('wrong credentials response maps to the typed failure', () async {
      final RecordingAuthAdapter adapter = RecordingAuthAdapter(
        responseStatusCode: 400,
        responseBody: <String, dynamic>{'error_code': 'invalid_credentials'},
      );
      final RemoteDataSourceImplementation dataSource = createDataSource(
        adapter,
      );

      final Either<Failure, SupabaseSessionEntity> result = await dataSource
          .signInWithEmailPassword(
            email: 'test@example.invalid',
            password: 'synthetic-password',
            cancelToken: CancelToken(),
          );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<InvalidCredentialFailure>(),
      );
    });

    test(
      'malformed session response is rejected as invalid response',
      () async {
        final RecordingAuthAdapter adapter = RecordingAuthAdapter(
          responseBody: <String, dynamic>{'access_token': 'incomplete'},
        );
        final RemoteDataSourceImplementation dataSource = createDataSource(
          adapter,
        );

        final Either<Failure, SupabaseSessionEntity> result = await dataSource
            .signInWithEmailPassword(
              email: 'test@example.invalid',
              password: 'synthetic-password',
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          isA<InvalidResponseFailure>(),
        );
      },
    );

    test(
      'OAuth authorization includes PKCE challenge and state in redirect',
      () {
        final RecordingAuthAdapter adapter = RecordingAuthAdapter();
        final RemoteDataSourceImplementation dataSource = createDataSource(
          adapter,
        );

        final Uri authorizationUri = dataSource.createOAuthAuthorizationUri(
          provider: OAuthProvider.google,
          redirectUri: 'com.example.shopping.auth://callback',
          codeChallenge: 'synthetic-challenge',
          state: 'synthetic-state',
        );

        final Uri callbackUri = Uri.parse(
          authorizationUri.queryParameters['redirect_to']!,
        );
        expect(authorizationUri.queryParameters['provider'], 'google');
        expect(
          authorizationUri.queryParameters['code_challenge'],
          'synthetic-challenge',
        );
        expect(
          authorizationUri.queryParameters['code_challenge_method'],
          's256',
        );
        expect(callbackUri.queryParameters['state'], 'synthetic-state');
      },
    );

    test('password update adds the temporary session bearer token', () async {
      final RecordingAuthAdapter adapter = RecordingAuthAdapter();
      final RemoteDataSourceImplementation dataSource = createDataSource(
        adapter,
      );

      final Either<Failure, Unit> result = await dataSource.updatePassword(
        password: 'synthetic-new-password',
        accessToken: 'synthetic-access-token',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(adapter.requests.single.method, 'PUT');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer synthetic-access-token',
      );
    });
  });
}

RemoteDataSourceImplementation createDataSource(RecordingAuthAdapter adapter) {
  final Dio dio = Dio()..httpClientAdapter = adapter;
  return RemoteDataSourceImplementation(
    dioHelper: DioHelper(dio: dio),
    configuration: const SupabaseRestConfiguration(
      projectUrl: 'https://project.example.invalid',
      publishableKey: 'synthetic-publishable-key',
    ),
  );
}

Map<String, dynamic> readRequestBody(RequestOptions requestOptions) {
  final dynamic requestData = requestOptions.data;
  if (requestData is Map<String, dynamic>) return requestData;
  if (requestData is String) {
    return jsonDecode(requestData) as Map<String, dynamic>;
  }
  throw StateError('Unexpected synthetic request body type');
}

Map<String, dynamic> validSessionJson() => <String, dynamic>{
  'access_token': 'synthetic-access-token',
  'refresh_token': 'synthetic-refresh-token',
  'expires_in': 3600,
  'user': <String, dynamic>{
    'id': 'user-test',
    'app_metadata': <String, dynamic>{
      'providers': <String>['phone'],
    },
  },
};

class RecordingAuthAdapter implements HttpClientAdapter {
  RecordingAuthAdapter({
    this.responseStatusCode = 200,
    Map<String, dynamic>? responseBody,
  }) : responseBody = responseBody ?? <String, dynamic>{};

  int responseStatusCode;
  Map<String, dynamic> responseBody;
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
