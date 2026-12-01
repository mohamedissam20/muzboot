import 'dart:typed_data';

class ProfileImageDataModel {
  final Uint8List bytes;
  final String mimeType;
  final String extension;

  const ProfileImageDataModel({
    required this.bytes,
    required this.mimeType,
    required this.extension,
  });
}
