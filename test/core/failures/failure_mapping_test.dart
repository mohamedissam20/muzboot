import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/error_failures/runtime_failures.dart';
import 'package:shopping/user/core/failures/error_failures/exception_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/file_system_failures/file_system_failures.dart';
import 'package:shopping/user/core/failures/format_failures/format_failures.dart';
import 'package:shopping/user/core/failures/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/network_failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/failures/network_failures/bad_response/from_bad_response.dart';
import 'package:shopping/user/core/failures/network_failures/http/from_http_status.dart';
import 'package:shopping/user/core/failures/network_failures/http/http_status_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_transport_failures.dart';
import 'package:shopping/user/core/failures/platform_failures/platform_failures.dart';
import 'package:shopping/user/core/failures/resource_failures/resource_failures.dart';
import 'package:shopping/user/core/failures/timeout_failures/timeout_failures.dart';

void main() {
  group('FailureMapper', () {
    test('preserves typed failures and maps common Dart exceptions', () {
      const UnknownFailure originalFailure = UnknownFailure(
        message: 'original',
      );
      expect(FailureMapper.fromObject(originalFailure), same(originalFailure));
      expect(
        FailureMapper.fromObject(StateError('invalid')),
        isA<InvalidStateFailure>(),
      );
      expect(
        FailureMapper.fromObject(ArgumentError('invalid')),
        isA<ArgumentErrorFailure>(),
      );
      expect(
        FailureMapper.fromObject(FormatException('bad data')),
        isA<FormatFailure>(),
      );
      expect(
        FailureMapper.fromObject(TimeoutException('expired')),
        isA<TimeoutFailure>(),
      );
      expect(FailureMapper.fromObject(Object()), isA<ThrownObjectFailure>());
    });

    test('maps platform and filesystem exceptions with their raw causes', () {
      final PlatformException platformError = PlatformException(
        code: 'channel-error',
        message: 'Unavailable',
      );
      final Failure platformFailure = FailureMapper.fromObject(platformError);
      expect(platformFailure, isA<NativeChannelFailure>());
      expect(platformFailure.rawError, same(platformError));

      final FileSystemException fileError = FileSystemException(
        'Permission denied',
        '/tmp/item',
      );
      final Failure fileFailure = FailureMapper.fromObject(fileError);
      expect(fileFailure, isA<FilePermissionDeniedFailure>());
      expect(fileFailure.rawError, same(fileError));
    });

    test('maps Dio cancellation and transport timeouts', () {
      final RequestOptions requestOptions = RequestOptions(path: '/items');
      final Failure cancelFailure = FailureMapper.fromObject(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.cancel,
        ),
      );
      final Failure timeoutFailure = FailureMapper.fromObject(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.connectionTimeout,
        ),
      );

      expect(cancelFailure, isA<CancelledRequestFailure>());
      expect(timeoutFailure, isA<ConnectionTimeoutFailure>());
    });
  });

  group('HTTP status mapping', () {
    Failure mapStatus(int statusCode) => FromHttpStatus.fromStatusCode(
      statusCode: statusCode,
      rawError: StateError('HTTP $statusCode'),
    );

    test('maps representative client, server, and unknown statuses', () {
      expect(mapStatus(400), isA<InvalidArgumentFailure>());
      expect(mapStatus(401), isA<UnauthorizedFailure>());
      expect(mapStatus(404), isA<NotFoundFailure>());
      expect(mapStatus(429), isA<TooManyRequestsFailure>());
      expect(mapStatus(500), isA<ServerFailure>());
      expect(mapStatus(503), isA<ServiceUnavailableFailure>());
      expect(mapStatus(599), isA<UnexpectedHttpStatusFailure>());
    });

    test('classifies every explicitly supported status code', () {
      final Map<int, Type> expectedTypes = <int, Type>{
        400: InvalidArgumentFailure,
        401: UnauthorizedFailure,
        402: PaymentRequiredFailure,
        403: ForbiddenFailure,
        404: NotFoundFailure,
        405: MethodNotAllowedFailure,
        406: NotAcceptableFailure,
        407: ProxyAuthenticationRequiredFailure,
        408: RequestTimeoutFailure,
        409: ConflictFailure,
        410: GoneFailure,
        411: LengthRequiredFailure,
        412: PreconditionFailedFailure,
        413: PayloadTooLargeFailure,
        414: UriTooLongFailure,
        415: UnsupportedMediaTypeFailure,
        416: RangeNotSatisfiableFailure,
        417: ExpectationFailedFailure,
        421: MisdirectedRequestFailure,
        422: UnprocessableEntityFailure,
        423: LockedFailure,
        424: FailedDependencyFailure,
        425: TooEarlyFailure,
        426: UpgradeRequiredFailure,
        428: PreconditionRequiredFailure,
        429: TooManyRequestsFailure,
        431: RequestHeaderFieldsTooLargeFailure,
        451: UnavailableForLegalReasonsFailure,
        499: ClientClosedRequestFailure,
        500: ServerFailure,
        501: HttpNotImplementedFailure,
        502: ServerFailure,
        503: ServiceUnavailableFailure,
        504: ServerFailure,
        505: HttpVersionNotSupportedFailure,
        506: VariantAlsoNegotiatesFailure,
        507: InsufficientStorageFailure,
        508: LoopDetectedFailure,
        509: BandwidthLimitExceededFailure,
        510: NotExtendedFailure,
        511: NetworkAuthenticationRequiredFailure,
      };

      for (final MapEntry<int, Type> entry in expectedTypes.entries) {
        expect(
          mapStatus(entry.key).runtimeType,
          entry.value,
          reason: 'HTTP ${entry.key}',
        );
      }
    });

    test('keeps an explicit response code and message', () {
      final Failure failure = FromHttpStatus.fromStatusCode(
        statusCode: 409,
        responseCode: 'duplicate-item',
        message: 'The item already exists',
        rawError: StateError('conflict'),
      );

      expect(failure, isA<ConflictFailure>());
      expect(failure.code, 'duplicate-item');
      expect(failure.message, 'The item already exists');
    });
  });

  test(
    'maps known server response codes without inventing vendor failures',
    () {
      final Failure authFailure = FromBadResponse.failureFromApplicationCode(
        httpStatusCode: 400,
        responseCode: 'weak-password',
        responseMessage: 'Choose a stronger password',
        rawError: StateError('bad request'),
      )!;
      final Failure? unknownFailure =
          FromBadResponse.failureFromApplicationCode(
            httpStatusCode: 400,
            responseCode: 'provider-specific-code',
            responseMessage: null,
            rawError: StateError('bad request'),
          );

      expect(authFailure, isA<WeakPasswordFailure>());
      expect(authFailure.message, 'Choose a stronger password');
      expect(unknownFailure, isNull);
      expect(
        FromBadResponse.messageFromData('<html>proxy error</html>'),
        isNull,
      );
    },
  );
}
