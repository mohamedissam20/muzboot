import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';

import 'remote_data_source_abstraction.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SharedRepositoryImplementationMethods sharedRepository;

  RemoteDataSourceImplementation({
    required this.dioHelper,
    required this.sharedRepository,
  });

  @override
  Future<Either<Failure, Response>> createDocumentUser({
    required String accessToken,
    required String userId,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.post(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}',
      data: data,
      accessToken: SpecialAccessToken(accessToken),
      queryParameters: {'documentId': userId},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> deleteDocumentUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.delete(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId',
      accessToken: SpecialAccessToken(accessToken),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, String>> uploadUserImage({
    required String fullPath,
    required File image,
    required String accessToken,
    required CancelToken cancelToken,
  }) {
    return sharedRepository.uploadImage(
      fullPath: fullPath,
      image: image,
      accessToken: accessToken,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteUserImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) {
    return sharedRepository.deleteImage(
      fullPath: fullPath,
      accessToken: accessToken,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> createAccount({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.post(
      url: 'https://identitytoolkit.googleapis.com/v1/accounts:signUp',
      data: data,
      queryParameters: {'key': SecureApiKeys.wepApiKey},
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.post(
      url: 'https://identitytoolkit.googleapis.com/v1/accounts:delete',
      data: {'idToken': accessToken},
      queryParameters: {'key': SecureApiKeys.wepApiKey},
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }
}
