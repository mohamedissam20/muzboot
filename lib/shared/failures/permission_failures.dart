import 'failure_abstract_class.dart';

class CameraPermissionFailure extends Failure{
  CameraPermissionFailure(super.message);
}

class CameraPermissionException implements Exception{
  final String message;
  const CameraPermissionException([this.message = "Camera Permission Exception"]);
}

class GalleryPermissionFailure extends Failure{
  GalleryPermissionFailure(super.message);
}

class GalleryPermissionException implements Exception{
  final String message;
  const GalleryPermissionException([this.message = "Gallery Permission Exception"]);
}

class LocationPermissionFailure extends Failure{
  LocationPermissionFailure(super.message);
}

class LocationDisabledFailure extends Failure{
  LocationDisabledFailure(super.message);
}

class LocationPermissionException implements Exception{
  final String message;
  const LocationPermissionException([this.message = "Location Permission Exception"]);
}