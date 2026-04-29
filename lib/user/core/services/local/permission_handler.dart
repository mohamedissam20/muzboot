import 'dart:async';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:shopping/user/core/error/app_error.dart';

import '../../failures/failure_mapper.dart';
import '../../failures/permission_failures/permission_failures.dart';

/// ------------------------------------------------------------
///                      ENUM TYPES
/// ------------------------------------------------------------
enum AppPermissionType { location, camera, gallery }

/// ------------------------------------------------------------
///             GLOBAL + PROFESSIONAL PERMISSIONS SERVICE
/// ------------------------------------------------------------
class PermissionHandlerService {
  /// ------------------------------------------------------------
  ///  MAIN PUBLIC METHOD TO REQUEST PERMISSION
  /// ------------------------------------------------------------
  Future<Either<AppError, Unit>> requestPermission({
    required AppPermissionType type,
  }) async {
    try {
      switch (type) {
        case AppPermissionType.location:
          return _handleLocationPermission();

        case AppPermissionType.camera:
          return _handleCameraPermission();

        case AppPermissionType.gallery:
          return _handleGalleryPermission();
      }
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  /// ------------------------------------------------------------
  ///  LOCATION PERMISSION (Geolocator) HANDLING
  /// ------------------------------------------------------------
  Future<Either<AppError, Unit>> _handleLocationPermission() async {
    final ph.Permission permission = ph.Permission.locationWhenInUse;

    ph.PermissionStatus status = await permission.status;
    final bool rationale = await permission.shouldShowRequestRationale;

    // Permanently denied
    if (status.isPermanentlyDenied) {
      return Left(LocationPermissionFailure(raw: null, stackTrace: null));
    }

    // Ask every time (denied but cannot show rationale and not permanently denied)
    if (status.isDenied && !rationale) {
      final newStatus = await permission.request();
      if (!newStatus.isGranted) {
        return Left(LocationPermissionFailure(raw: null, stackTrace: null));
      }
      return const Right(unit);
    }

    // Rationale (user needs explanation)
    if (rationale) {
      return Left(LocationPermissionFailure(raw: null, stackTrace: null));
    }

    // Normal first-time request
    if (!status.isGranted) {
      final req = await permission.request();
      if (!req.isGranted) {
        return Left(LocationPermissionFailure(raw: null, stackTrace: null));
      }
    }

    // Granted
    return const Right(unit);
  }

  /// ------------------------------------------------------------
  ///  CAMERA PERMISSION HANDLING
  /// ------------------------------------------------------------
  Future<Either<AppError, Unit>> _handleCameraPermission() async {
    final ph.Permission permission = ph.Permission.camera;

    ph.PermissionStatus status = await permission.status;
    final bool rationale = await permission.shouldShowRequestRationale;

    // Permanently denied
    if (status.isPermanentlyDenied) {
      return Left(CameraPermissionFailure(raw: null, stackTrace: null));
    }

    // --- Detect Ask Every Time ---
    if (status.isDenied && !rationale && !status.isPermanentlyDenied) {
      // اطلب permission فعليًا
      final newStatus = await permission.request();

      if (!newStatus.isGranted) {
        return Left(CameraPermissionFailure(raw: null, stackTrace: null));
      }

      return const Right(unit);
    }

    // Rationale (should show explanation)
    if (rationale) {
      return Left(CameraPermissionFailure(raw: null, stackTrace: null));
    }

    // Normal first-time request
    if (!status.isGranted) {
      final req = await permission.request();
      if (!req.isGranted) {
        return Left(CameraPermissionFailure(raw: null, stackTrace: null));
      }
    }

    return const Right(unit);
  }

  /// ------------------------------------------------------------
  ///  GALLERY / PHOTOS PERMISSION HANDLING
  /// ------------------------------------------------------------
  Future<Either<AppError, Unit>> _handleGalleryPermission() async {
    ph.Permission permission;

    if (Platform.isAndroid) {
      final sdk = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
      permission = sdk >= 33 ? ph.Permission.photos : ph.Permission.storage;
    } else {
      permission = ph.Permission.photos;
    }

    ph.PermissionStatus status = await permission.status;
    final bool rationale = await permission.shouldShowRequestRationale;

    if (Platform.isIOS && status == ph.PermissionStatus.limited) {
      return const Right(unit);
    }

    // Permanently denied
    if (status.isPermanentlyDenied) {
      return Left(GalleryPermissionFailure(raw: null, stackTrace: null));
    }

    // --- Detect Ask Every Time ---
    if (status.isDenied && !rationale && !status.isPermanentlyDenied) {
      final newStatus = await permission.request();

      if (!newStatus.isGranted && newStatus != ph.PermissionStatus.limited) {
        return Left(GalleryPermissionFailure(raw: null, stackTrace: null));
      }

      return const Right(unit);
    }

    if (rationale) {
      return Left(GalleryPermissionFailure(raw: null, stackTrace: null));
    }

    if (!status.isGranted) {
      final req = await permission.request();
      if (!req.isGranted && req != ph.PermissionStatus.limited) {
        return Left(GalleryPermissionFailure(raw: null, stackTrace: null));
      }
    }

    return const Right(unit);
  }
}
