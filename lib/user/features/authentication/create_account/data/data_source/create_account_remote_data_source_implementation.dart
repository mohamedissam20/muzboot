import 'package:shopping/user/core/failures/failure.dart';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';

import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'create_account_remote_data_source_abstraction.dart';

class CreateAccountRemoteDataSourceImplementation
    implements CreateAccountRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SharedRepositoryImplementationMethods sharedRepo;

  CreateAccountRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.sharedRepo,
  });

  @override
  Future<Either<Failure, Response>> createDocumentUser({
    required String accessToken,
    required String userId,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}",
      data: data,
      accessToken: SpecialAccessToken(accessToken),
      queryParameters: {"documentId": userId},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> createAccount({
    required Map<String, dynamic> data,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url: "https://identitytoolkit.googleapis.com/v1/accounts:signUp",
      data: data,
      queryParameters: {"key": SecureApiKeys.wepApiKey},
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
