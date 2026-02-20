import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';

import 'server_end_points.dart';
import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../failures/unknown_failure.dart';

mixin UploadImageMixin{
  Future<Either<Failure,String>> uploadImage({required String fullPath, required File image,required CancelToken cancelToken,required String? accessToken,required Dio dio})async{

    final data = await image.readAsBytes();

    try{
      final Response result = await dio.post(
        "https://firebasestorage.googleapis.com/v0/b/${ServerEndPoints.projectStorageBucketName}/o",
        options: accessToken == null ? Options(
            headers: {
              "Content-Type": lookupMimeType(image.path) ?? "application/octet-stream",
            }
        ) : Options(
            headers: {
              "Content-Type": lookupMimeType(image.path) ?? "application/octet-stream",
              "Authorization" : 'Bearer $accessToken'
            }
        ),
        queryParameters: {
          "uploadType" : "media",
          'name' : fullPath,
        },
        data: data,
        cancelToken: cancelToken,
      );

      if (result.data is String) {
        try {
          result.data = jsonDecode(result.data);
        } catch (_) {
          return Left(UnknownFailure("Invalid Response Format"));
        }
      }

      if (result.data is Map) {
        final map = result.data as Map;

        final downloadToken = map['downloadTokens'];
        final bucket = ServerEndPoints.projectStorageBucketName;
        final encodedPath = Uri.encodeComponent(fullPath);

        if (downloadToken != null) {
          final url =
              "https://firebasestorage.googleapis.com/v0/b/$bucket/o/$encodedPath?alt=media&token=$downloadToken";

          return Right(url);
        }
      }

      return Left(UnknownFailure("$result"));
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}