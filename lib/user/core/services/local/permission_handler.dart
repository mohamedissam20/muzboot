import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';

import '../../failures/failure_mapper.dart';
import '../../permissions/app_permission_type.dart';
export '../../permissions/app_permission_type.dart';

/// ------------------------------------------------------------
///             GLOBAL + PROFESSIONAL PERMISSIONS SERVICE
/// ------------------------------------------------------------
class PermissionHandlerService {
  Future<Either<Failure, Unit>> requestPermission({
    required AppPermissionType type,
  }) async {
    try {
      final ph.Permission permission;

      switch (type) {
        case AppPermissionType.location:
          permission = ph.Permission.locationWhenInUse;

        case AppPermissionType.camera:
          permission = ph.Permission.camera;

        case AppPermissionType.gallery:
          if (Platform.isAndroid) {
            final AndroidDeviceInfo deviceInfo =
                await DeviceInfoPlugin().androidInfo;
            permission = deviceInfo.version.sdkInt >= 33
                ? ph.Permission.photos
                : ph.Permission.storage;
          } else {
            permission = ph.Permission.photos;
          }
      }

      bool allowsAccess(ph.PermissionStatus status) {
        return status.isGranted ||
            (type == AppPermissionType.gallery && status.isLimited);
      }

      Failure failureForStatus(ph.PermissionStatus status) {
        final Object rawError = StateError(
          'Permission request ended with status $status',
        );
        final StackTrace stackTrace = StackTrace.current;

        return switch (type) {
          AppPermissionType.location =>
            status.isPermanentlyDenied
                ? LocationPermissionPermanentlyDeniedFailure(
                    rawError: rawError,
                    stackTrace: stackTrace,
                  )
                : LocationPermissionFailure(
                    rawError: rawError,
                    stackTrace: stackTrace,
                  ),
          AppPermissionType.camera =>
            status.isPermanentlyDenied
                ? CameraPermissionPermanentlyDeniedFailure(
                    rawError: rawError,
                    stackTrace: stackTrace,
                  )
                : CameraPermissionFailure(
                    rawError: rawError,
                    stackTrace: stackTrace,
                  ),
          AppPermissionType.gallery =>
            status.isPermanentlyDenied
                ? GalleryPermissionPermanentlyDeniedFailure(
                    rawError: rawError,
                    stackTrace: stackTrace,
                  )
                : GalleryPermissionFailure(
                    rawError: rawError,
                    stackTrace: stackTrace,
                  ),
        };
      }

      final ph.PermissionStatus currentStatus = await permission.status;
      if (allowsAccess(currentStatus)) return const Right(unit);
      if (currentStatus.isPermanentlyDenied || currentStatus.isRestricted) {
        return Left(failureForStatus(currentStatus));
      }

      final ph.PermissionStatus requestedStatus = await permission.request();
      if (allowsAccess(requestedStatus)) return const Right(unit);
      return Left(failureForStatus(requestedStatus));
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
