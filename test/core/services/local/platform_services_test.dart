import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart' as image_picker;
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/location_failures/location_failures.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
import 'package:shopping/user/core/services/local/get_images_helper.dart';
import 'package:shopping/user/core/services/local/location_helper.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';

const MethodChannel permissionChannel = MethodChannel(
  'flutter.baseflow.com/permissions/methods',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PermissionHandlerService', () {
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(permissionChannel, null);
    });

    test(
      'does not prompt again when camera permission is already granted',
      () async {
        final List<String> methods = <String>[];
        setPermissionResponses(
          currentStatus: 1,
          requestedStatus: 0,
          methods: methods,
        );
        final PermissionHandlerService service = PermissionHandlerService();

        final Either<Failure, Unit> result = await service.requestPermission(
          type: AppPermissionType.camera,
        );

        expect(result, const Right(unit));
        expect(methods, <String>['checkPermissionStatus']);
      },
    );

    test(
      'requests denied camera access and returns success when granted',
      () async {
        final List<String> methods = <String>[];
        setPermissionResponses(
          currentStatus: 0,
          requestedStatus: 1,
          methods: methods,
        );
        final PermissionHandlerService service = PermissionHandlerService();

        final Either<Failure, Unit> result = await service.requestPermission(
          type: AppPermissionType.camera,
        );

        expect(result, const Right(unit));
        expect(methods, <String>[
          'checkPermissionStatus',
          'requestPermissions',
        ]);
      },
    );

    test('maps denied and permanently denied camera states', () async {
      setPermissionResponses(currentStatus: 0, requestedStatus: 0);
      final PermissionHandlerService service = PermissionHandlerService();
      final Either<Failure, Unit> deniedResult = await service
          .requestPermission(type: AppPermissionType.camera);

      setPermissionResponses(currentStatus: 4, requestedStatus: 0);
      final Either<Failure, Unit> permanentResult = await service
          .requestPermission(type: AppPermissionType.camera);

      expect(
        deniedResult.swap().getOrElse(
          () => throw StateError('Expected camera denial'),
        ),
        isA<CameraPermissionFailure>(),
      );
      expect(
        permanentResult.swap().getOrElse(
          () => throw StateError('Expected permanent camera denial'),
        ),
        isA<CameraPermissionPermanentlyDeniedFailure>(),
      );
    });

    test('accepts limited photo access for the gallery', () async {
      setPermissionResponses(currentStatus: 3, requestedStatus: 0);
      final PermissionHandlerService service = PermissionHandlerService();

      final Either<Failure, Unit> result = await service.requestPermission(
        type: AppPermissionType.gallery,
      );

      expect(result, const Right(unit));
    });
  });

  group('LocationHelper', () {
    late GeolocatorPlatform originalPlatform;

    setUp(() {
      originalPlatform = GeolocatorPlatform.instance;
    });

    tearDown(() {
      GeolocatorPlatform.instance = originalPlatform;
    });

    test(
      'returns a typed failure while location services are disabled',
      () async {
        final FakeGeolocatorPlatform fakePlatform = FakeGeolocatorPlatform(
          serviceEnabled: false,
        );
        GeolocatorPlatform.instance = fakePlatform;
        final LocationHelper helper = LocationHelper();

        final Either<Failure, Position> result = await helper
            .getCurrentUserLocation();

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected disabled-location failure'),
          ),
          isA<LocationServiceDisabledFailure>(),
        );
        expect(fakePlatform.locationRequestCount, 0);
      },
    );

    test('returns the current position and maps permission denial', () async {
      final FakeGeolocatorPlatform fakePlatform = FakeGeolocatorPlatform(
        serviceEnabled: true,
      );
      GeolocatorPlatform.instance = fakePlatform;
      final LocationHelper helper = LocationHelper();

      final Either<Failure, Position> successResult = await helper
          .getCurrentUserLocation();

      expect(
        successResult
            .getOrElse(() => throw StateError('Expected a location'))
            .latitude,
        30.0444,
      );

      fakePlatform.shouldDenyLocation = true;
      final Either<Failure, Position> deniedResult = await helper
          .getCurrentUserLocation();
      expect(
        deniedResult.swap().getOrElse(
          () => throw StateError('Expected location denial'),
        ),
        isA<LocationPermissionFailure>(),
      );
    });
  });

  test(
    'GetImagesHelper stops before opening a picker when permission is denied',
    () async {
      final Failure permissionFailure = CameraPermissionFailure(
        rawError: StateError('camera denied'),
        stackTrace: StackTrace.current,
      );
      final GetImagesHelper helper = GetImagesHelper(
        permissionHandler: DeniedPermissionHandler(permissionFailure),
      );

      final Either<Failure, File> result = await helper.getImage(
        imageSource: image_picker.ImageSource.camera,
      );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected denial')),
        same(permissionFailure),
      );
    },
  );
}

void setPermissionResponses({
  required int currentStatus,
  required int requestedStatus,
  List<String>? methods,
}) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(permissionChannel, (MethodCall call) async {
        methods?.add(call.method);
        if (call.method == 'checkPermissionStatus') return currentStatus;
        if (call.method == 'requestPermissions') {
          final List<Object?> permissionIds = call.arguments! as List<Object?>;
          return <int, int>{
            for (final Object? permissionId in permissionIds)
              permissionId! as int: requestedStatus,
          };
        }
        throw MissingPluginException('Unexpected method ${call.method}');
      });
}

class FakeGeolocatorPlatform extends GeolocatorPlatform {
  FakeGeolocatorPlatform({required this.serviceEnabled});

  final bool serviceEnabled;
  bool shouldDenyLocation = false;
  int locationRequestCount = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    locationRequestCount++;
    if (shouldDenyLocation) throw PermissionDeniedException('denied');
    return Position(
      longitude: 31.2357,
      latitude: 30.0444,
      timestamp: DateTime.utc(2026),
      accuracy: 5,
      altitude: 20,
      altitudeAccuracy: 2,
      heading: 0,
      headingAccuracy: 1,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

class DeniedPermissionHandler extends PermissionHandlerService {
  DeniedPermissionHandler(this.failure);

  final Failure failure;

  @override
  Future<Either<Failure, Unit>> requestPermission({
    required AppPermissionType type,
  }) async => Left(failure);
}
