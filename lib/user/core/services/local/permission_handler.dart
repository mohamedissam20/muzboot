import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:shopping/user/core/failures/failure.dart';

import '../../failures/failure_mapper.dart';
import '../../failures/permission_failures/permission_exceptions.dart';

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
  Future<Either<Failure, Unit>> requestPermission({
    required AppPermissionType type,
  }) async {
    try {
      switch (type) {
        case AppPermissionType.location:
          return await _handleLocationPermission();

        case AppPermissionType.camera:
          return await _handleCameraPermission();

        case AppPermissionType.gallery:
          return await _handleGalleryPermission();
      }
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  /// ------------------------------------------------------------
  ///  LOCATION PERMISSION (Geolocator) HANDLING
  /// ------------------------------------------------------------
  Future<Either<Failure, Unit>> _handleLocationPermission() async {
    try {
      final ph.Permission permission = ph.Permission.locationWhenInUse;

      final ph.PermissionStatus status = await permission.status;

      if (status.isPermanentlyDenied) {
        throw const LocationPermissionPermanentlyDeniedException();
      }

      if (status.isGranted) return const Right(unit);

      final ph.PermissionStatus requestedStatus = await permission.request();
      if (requestedStatus.isPermanentlyDenied) {
        throw const LocationPermissionPermanentlyDeniedException();
      }
      if (!requestedStatus.isGranted) {
        throw const LocationPermissionException();
      }

      return const Right(unit);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  /// ------------------------------------------------------------
  ///  CAMERA PERMISSION HANDLING
  /// ------------------------------------------------------------
  Future<Either<Failure, Unit>> _handleCameraPermission() async {
    try {
      final ph.Permission permission = ph.Permission.camera;

      ph.PermissionStatus status = await permission.status;
      final bool rationale = await permission.shouldShowRequestRationale;

      // Permanently denied
      if (status.isPermanentlyDenied) {
        throw const CameraPermissionPermanentlyDeniedException();
      }

      // --- Detect Ask Every Time ---
      if (status.isDenied && !rationale && !status.isPermanentlyDenied) {
        final newStatus = await permission.request();

        if (!newStatus.isGranted) {
          throw const CameraPermissionException();
        }

        return const Right(unit);
      }

      // Rationale (should show explanation)
      if (rationale) {
        throw const CameraPermissionException();
      }

      // Normal first-time request
      if (!status.isGranted) {
        final req = await permission.request();

        if (!req.isGranted) {
          throw const CameraPermissionException();
        }
      }

      return const Right(unit);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  /// ------------------------------------------------------------
  ///  GALLERY / PHOTOS PERMISSION HANDLING
  /// ------------------------------------------------------------
  Future<Either<Failure, Unit>> _handleGalleryPermission() async {
    try {
      ph.Permission permission;

      if (Platform.isAndroid) {
        final sdk = (await DeviceInfoPlugin().androidInfo).version.sdkInt;

        permission =
            sdk >= 33 ? ph.Permission.photos : ph.Permission.storage;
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
        throw const GalleryPermissionPermanentlyDeniedException();
      }

      // --- Detect Ask Every Time ---
      if (status.isDenied && !rationale && !status.isPermanentlyDenied) {
        final newStatus = await permission.request();

        if (!newStatus.isGranted &&
            newStatus != ph.PermissionStatus.limited) {
          throw const GalleryPermissionException();
        }

        return const Right(unit);
      }

      // Rationale
      if (rationale) {
        throw const GalleryPermissionException();
      }

      // Normal first-time request
      if (!status.isGranted) {
        final req = await permission.request();

        if (!req.isGranted &&
            req != ph.PermissionStatus.limited) {
          throw const GalleryPermissionException();
        }
      }

      return const Right(unit);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
