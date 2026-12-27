import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_model.dart';
import 'package:shopping/user/core/entities_and_models/session/session_model.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';

void main() {
  group('AuthenticationUserModel', () {
    test('parses optional values and supplies safe defaults', () {
      final AuthenticationUserModel model = AuthenticationUserModel.fromJson(
        <String, dynamic>{'id': 'user-1'},
      );

      expect(model.id, 'user-1');
      expect(model.email, isNull);
      expect(model.isAnonymous, isFalse);
      expect(model.appMetadata, isEmpty);
      expect(model.userMetadata, isEmpty);
      expect(model.identities, isEmpty);
    });

    test('parses and maps the fields used by the Authentication domain', () {
      final AuthenticationUserModel model = AuthenticationUserModel.fromJson(
        <String, dynamic>{
          'id': ' user-1 ',
          'email': 'person@example.test',
          'email_confirmed_at': '2026-01-01T00:00:00Z',
          'phone': '+10000000000',
          'phone_confirmed_at': '2026-01-02T00:00:00Z',
          'is_anonymous': true,
          'app_metadata': <String, dynamic>{'provider': 'email'},
          'user_metadata': <String, dynamic>{'name': 'Test User'},
          'identities': <Object?>[
            <String, dynamic>{'identity_id': 'identity-1'},
          ],
        },
      );

      expect(model.id, 'user-1');
      expect(model.identities.single['identity_id'], 'identity-1');
      expect(
        model.toEntity(),
        const AuthenticationUserEntity(
          id: 'user-1',
          email: 'person@example.test',
          emailConfirmedAt: '2026-01-01T00:00:00Z',
          phone: '+10000000000',
          phoneConfirmedAt: '2026-01-02T00:00:00Z',
          isAnonymous: true,
        ),
      );
    });

    test('maps remote onboarding preferences and registration attempt metadata', () {
      final AuthenticationUserModel model = AuthenticationUserModel.fromJson(
        <String, dynamic>{
          'id': 'user-1',
          'user_metadata': <String, dynamic>{
            'remote_preferences': <String, dynamic>{
              'basic_info_skipped': true,
              'at_least_one_location_skipped': false,
            },
            'registration_attempt_id': 'attempt-1',
          },
        },
      );

      expect(model.toEntity().remotePreferences.basicInfoSkipped, isTrue);
      expect(
        model.toEntity().remotePreferences.atLeastOneLocationSkipped,
        isFalse,
      );
      expect(model.toEntity().registrationAttemptId, 'attempt-1');
    });

    test('rejects a missing or blank required user id', () {
      for (final Map<String, dynamic> json in <Map<String, dynamic>>[
        <String, dynamic>{},
        <String, dynamic>{'id': '  '},
        <String, dynamic>{'id': 1},
      ]) {
        expect(
          () => AuthenticationUserModel.fromJson(json),
          throwsA(isA<FormatException>()),
        );
      }
    });

    test('rejects malformed optional fields and identity entries', () {
      final List<Map<String, dynamic>> malformedUsers = <Map<String, dynamic>>[
        <String, dynamic>{'id': 'user-1', 'email': 4},
        <String, dynamic>{'id': 'user-1', 'is_anonymous': 'true'},
        <String, dynamic>{'id': 'user-1', 'app_metadata': <Object>[]},
        <String, dynamic>{
          'id': 'user-1',
          'identities': <Object?>['bad'],
        },
        <String, dynamic>{
          'id': 'user-1',
          'user_metadata': <String, dynamic>{
            'remote_preferences': <String, dynamic>{
              'basic_info_skipped': 'true',
            },
          },
        },
      ];

      for (final Map<String, dynamic> json in malformedUsers) {
        expect(
          () => AuthenticationUserModel.fromJson(json),
          throwsA(isA<FormatException>()),
        );
      }
    });

    test('round-trips its provider JSON fields', () {
      final AuthenticationUserModel original = AuthenticationUserModel.fromJson(
        <String, dynamic>{
          'id': 'user-1',
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'person@example.test',
          'is_anonymous': false,
          'app_metadata': <String, dynamic>{'provider': 'email'},
          'user_metadata': <String, dynamic>{'display_name': 'Test'},
          'identities': <Object?>[
            <String, dynamic>{'identity_id': 'identity-1'},
          ],
        },
      );

      final AuthenticationUserModel restored = AuthenticationUserModel.fromJson(
        original.toJson(),
      );

      expect(restored.id, original.id);
      expect(restored.appMetadata, original.appMetadata);
      expect(restored.userMetadata, original.userMetadata);
      expect(restored.identities, original.identities);
    });
  });

  group('SessionModel', () {
    test('parses a valid session and maps its user to the domain entity', () {
      final SessionModel model = SessionModel.fromJson(<String, dynamic>{
        'access_token': 'access-1',
        'token_type': 'bearer',
        'expires_in': 3600,
        'expires_at': 1900000000,
        'refresh_token': 'refresh-1',
        'user': <String, dynamic>{
          'id': 'user-1',
          'email': 'person@example.test',
        },
      });

      expect(model.accessToken, 'access-1');
      expect(model.expiresIn, 3600);
      expect(model.expiresAt, 1900000000);
      expect(model.toEntity().user.id, 'user-1');
    });

    test('allows an omitted nullable expiration timestamp', () {
      final SessionModel model = SessionModel.fromJson(<String, dynamic>{
        'access_token': 'access-1',
        'token_type': 'bearer',
        'expires_in': 3600,
        'refresh_token': 'refresh-1',
        'user': <String, dynamic>{'id': 'user-1'},
      });

      expect(model.expiresAt, isNull);
    });

    test('rejects missing, empty, and wrong-type required session values', () {
      final Map<String, dynamic> validSession = <String, dynamic>{
        'access_token': 'access-1',
        'token_type': 'bearer',
        'expires_in': 3600,
        'refresh_token': 'refresh-1',
        'user': <String, dynamic>{'id': 'user-1'},
      };

      for (final String key in <String>[
        'access_token',
        'token_type',
        'expires_in',
        'refresh_token',
        'user',
      ]) {
        final Map<String, dynamic> malformed = Map<String, dynamic>.from(
          validSession,
        )..remove(key);
        expect(
          () => SessionModel.fromJson(malformed),
          throwsA(isA<FormatException>()),
          reason: 'missing $key',
        );
      }

      for (final String key in <String>[
        'access_token',
        'token_type',
        'refresh_token',
      ]) {
        final Map<String, dynamic> malformed = Map<String, dynamic>.from(
          validSession,
        )..[key] = '  ';
        expect(
          () => SessionModel.fromJson(malformed),
          throwsA(isA<FormatException>()),
          reason: 'blank $key',
        );
      }
    });

    test('rejects invalid expiration and nested user structures', () {
      final Map<String, dynamic> validSession = <String, dynamic>{
        'access_token': 'access-1',
        'token_type': 'bearer',
        'expires_in': 3600,
        'refresh_token': 'refresh-1',
        'user': <String, dynamic>{'id': 'user-1'},
      };

      for (final Object? expiresIn in <Object?>[0, -1, 1.5, '3600', null]) {
        final Map<String, dynamic> malformed = Map<String, dynamic>.from(
          validSession,
        )..['expires_in'] = expiresIn;
        expect(
          () => SessionModel.fromJson(malformed),
          throwsA(isA<FormatException>()),
          reason: 'expires_in: $expiresIn',
        );
      }

      final Map<String, dynamic> invalidExpirationDate =
          Map<String, dynamic>.from(validSession)
            ..['expires_at'] = 'not-a-number';
      expect(
        () => SessionModel.fromJson(invalidExpirationDate),
        throwsA(isA<FormatException>()),
      );

      final Map<String, dynamic> fractionalExpirationDate =
          Map<String, dynamic>.from(validSession)
            ..['expires_at'] = 1900000000.5;
      expect(
        () => SessionModel.fromJson(fractionalExpirationDate),
        throwsA(isA<FormatException>()),
      );

      final Map<String, dynamic> invalidUser = Map<String, dynamic>.from(
        validSession,
      )..['user'] = 'user-1';
      expect(
        () => SessionModel.fromJson(invalidUser),
        throwsA(isA<FormatException>()),
      );
    });

    test('round-trips a session through JSON', () {
      final SessionModel original = SessionModel.fromJson(<String, dynamic>{
        'access_token': 'access-1',
        'token_type': 'bearer',
        'expires_in': 3600,
        'expires_at': 1900000000,
        'refresh_token': 'refresh-1',
        'user': <String, dynamic>{'id': 'user-1'},
      });

      final SessionModel restored = SessionModel.fromJson(original.toJson());

      expect(restored.accessToken, original.accessToken);
      expect(restored.refreshToken, original.refreshToken);
      expect(restored.user.id, original.user.id);
      expect(restored.toEntity(), original.toEntity());
    });
  });
}
