import 'dart:async';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import '../../../shared/failures/failure_abstract_class.dart';
import '../failures/permission_failures.dart';
import '../failures/unknown_failure.dart';


/// ------------------------------------------------------------
///                      ENUM TYPES
/// ------------------------------------------------------------
enum AppPermissionType {
  location,
  camera,
  gallery,
}

/// ------------------------------------------------------------
///             GLOBAL + PROFESSIONAL PERMISSIONS SERVICE
/// ------------------------------------------------------------
class PermissionHandlerService {

  /// ------------------------------------------------------------
  ///  MAIN PUBLIC METHOD TO REQUEST PERMISSION
  /// ------------------------------------------------------------
  Future<Either<Failure, Unit>> requestPermission({
    required AppPermissionType type,
  })
  async {
    try {
      switch (type) {
        case AppPermissionType.location:
          return _handleLocationPermission();

        case AppPermissionType.camera:
          return _handleCameraPermission();

        case AppPermissionType.gallery:
          return _handleGalleryPermission();
      }
    } on PlatformException catch (e) {
      return Left(UnknownFailure("Platform Error: ${e.message}"));
    } catch (e) {
      return Left(UnknownFailure("Unexpected Permission Error: $e"));
    }
  }

  /// ------------------------------------------------------------
  ///  LOCATION PERMISSION (Geolocator) HANDLING
  /// ------------------------------------------------------------
  Future<Either<Failure, Unit>> _handleLocationPermission() async {
    final ph.Permission permission = ph.Permission.locationWhenInUse;

    ph.PermissionStatus status = await permission.status;
    final bool rationale = await permission.shouldShowRequestRationale;

    // Permanently denied
    if (status.isPermanentlyDenied) {
      return Left(LocationPermissionFailure(
          "Location Permission Permanently Denied. Please enable it from settings."));
    }

    // Ask every time (denied but cannot show rationale and not permanently denied)
    if (status.isDenied && !rationale) {
      final newStatus = await permission.request();
      if (!newStatus.isGranted) {
        return Left(LocationPermissionFailure("Location Permission Denied"));
      }
      return const Right(unit);
    }

    // Rationale (user needs explanation)
    if (rationale) {
      return Left(LocationPermissionFailure(
          "Please enable location permission to continue"));
    }

    // Normal first-time request
    if (!status.isGranted) {
      final req = await permission.request();
      if (!req.isGranted) {
        return Left(LocationPermissionFailure("Location Permission Denied"));
      }
    }

    // Granted
    return const Right(unit);
  }


  /// ------------------------------------------------------------
  ///  CAMERA PERMISSION HANDLING
  /// ------------------------------------------------------------
  Future<Either<Failure, Unit>> _handleCameraPermission() async {
    final ph.Permission permission = ph.Permission.camera;

    ph.PermissionStatus status = await permission.status;
    final bool rationale = await permission.shouldShowRequestRationale;

    // Permanently denied
    if (status.isPermanentlyDenied) {
      return Left(CameraPermissionFailure("Camera Permission Permanently Denied"));
    }

    // --- Detect Ask Every Time ---
    if (status.isDenied && !rationale && !status.isPermanentlyDenied) {
      // اطلب permission فعليًا
      final newStatus = await permission.request();

      if (!newStatus.isGranted) {
        return Left(CameraPermissionFailure("Camera Permission Denied"));
      }

      return const Right(unit);
    }

    // Rationale (should show explanation)
    if (rationale) {
      return Left(CameraPermissionFailure("Please enable camera permission to continue"));
    }

    // Normal first-time request
    if (!status.isGranted) {
      final req = await permission.request();
      if (!req.isGranted) {
        return Left(CameraPermissionFailure("Camera Permission Denied"));
      }
    }

    return const Right(unit);
  }

  /// ------------------------------------------------------------
  ///  GALLERY / PHOTOS PERMISSION HANDLING
  /// ------------------------------------------------------------
  Future<Either<Failure, Unit>> _handleGalleryPermission() async {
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
      return Left(GalleryPermissionFailure("Gallery Permission Permanently Denied"));
    }

    // --- Detect Ask Every Time ---
    if (status.isDenied && !rationale && !status.isPermanentlyDenied) {
      final newStatus = await permission.request();

      if (!newStatus.isGranted && newStatus != ph.PermissionStatus.limited) {
        return Left(GalleryPermissionFailure("Gallery Permission Denied"));
      }

      return const Right(unit);
    }

    if (rationale) {
      return Left(GalleryPermissionFailure("Please enable gallery permission to continue"));
    }

    if (!status.isGranted) {
      final req = await permission.request();
      if (!req.isGranted && req != ph.PermissionStatus.limited) {
        return Left(GalleryPermissionFailure("Gallery Permission Denied"));
      }
    }

    return const Right(unit);
  }
}
