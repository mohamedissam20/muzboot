import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:shopping/shared/secure/secure_api_keys.dart';

import 'server_end_points.dart';
import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../failures/unknown_failure.dart';

mixin UploadImageMixin {
  Future<Either<Failure, String>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
    required String? accessToken,
    required Dio dio,
  }) async {
    final data = await image.readAsBytes();

    try {
      final Response result = await dio.post(
        "${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/$fullPath",
        options: Options(
          headers: {
            "Content-Type":
                lookupMimeType(image.path) ?? "application/octet-stream",
            "Authorization": 'Bearer ${SecureApiKeys.supabaseKey}',
          },
        ),
        data: Stream.fromIterable([data]),
        cancelToken: cancelToken,
      );

      if (result.statusCode == 200 || result.statusCode == 201) {
        final url =
            "${ServerEndPoints.supabaseUrl}/storage/v1/object/public/${ServerEndPoints.supabaseBucketName}/$fullPath";
        return Right(url);
      }

      return Left(UnknownFailure("$result"));
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
