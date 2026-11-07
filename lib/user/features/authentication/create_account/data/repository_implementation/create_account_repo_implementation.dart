import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';

import '../data_source/create_account_remote_data_source_abstraction.dart';

class CreateAccountRepoImplementation implements CreateAccountRepoAbstraction {
  final CreateAccountRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  CreateAccountRepoImplementation({
    required this.remoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

  Future<Failure> _compensateCreatedAccount({
    required LoginOrSignUpResultModel loginModel,
    required String? imagePath,
    required Failure originalFailure,
  }) async {
    final cleanupCancelToken = CancelToken();

    if (imagePath != null) {
      final imageCleanupResult = await sharedRepositoryImplementationMethods
          .deleteImage(
            fullPath: imagePath,
            accessToken: loginModel.accessToken,
            cancelToken: cleanupCancelToken,
          );
      if (imageCleanupResult.isLeft()) {
        final cleanupFailure = imageCleanupResult.swap().getOrElse(
          () => throw StateError('Expected an image cleanup failure'),
        );
        return _compensationFailure(originalFailure, cleanupFailure);
      }
    }

    final authCleanupResult = await remoteDataSourceAbstraction
        .deleteAuthAccount(
          accessToken: loginModel.accessToken,
          cancelToken: cleanupCancelToken,
        );
    if (authCleanupResult.isLeft()) {
      final cleanupFailure = authCleanupResult.swap().getOrElse(
        () => throw StateError('Expected an auth cleanup failure'),
      );
      return _compensationFailure(originalFailure, cleanupFailure);
    }

    return originalFailure;
  }

  Failure _compensationFailure(
    Failure originalFailure,
    Failure cleanupFailure,
  ) => UnknownFailure(
    message:
        '${originalFailure.message} Automatic account cleanup did not finish; please contact support.',
    rawError: <String, Object?>{
      'originalError': originalFailure.rawError,
      'cleanupError': cleanupFailure.rawError,
    },
    stackTrace: cleanupFailure.stackTrace,
  );

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> createAccount({
    required UserEntity user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> authData = {
      "email": user.email,
      "password": password,
      "returnSecureToken": true,
    };

    final result = await remoteDataSourceAbstraction.createAccount(
      data: authData,
      image: image,
      cancelToken: cancelToken,
    );
    return result.fold((error) => Left(error), (Response response) async {
      late final LoginOrSignUpResultModel loginModel;
      try {
        final responseData = response.data;
        if (responseData is! Map<String, dynamic>) {
          throw const FormatException(
            'Firebase returned a non-object response',
          );
        }
        loginModel = LoginOrSignUpResultModel.fromJson(responseData);
      } catch (error, stackTrace) {
        return Left(
          InvalidResponseFailure(
            message: 'Firebase returned an invalid account creation response',
            rawError: error,
            stackTrace: stackTrace,
          ),
        );
      }

      String? imageUrl;
      String? imagePath;

      if (image != null) {
        imagePath =
            '${ServerEndPoints.userImageEndPoint}/${loginModel.createdId}/${ServerEndPoints.userImageFolder}/${path.basename(image.path)}';
        final Either<Failure, String> uploadImageResult =
            await sharedRepositoryImplementationMethods.uploadImage(
              fullPath: imagePath,
              image: image,
              cancelToken: cancelToken,
              accessToken: loginModel.accessToken,
            );

        if (uploadImageResult.isLeft()) {
          final Failure failure = uploadImageResult.swap().getOrElse(
            () => throw Exception(),
          );
          return Left(
            await _compensateCreatedAccount(
              loginModel: loginModel,
              imagePath: imagePath,
              originalFailure: failure,
            ),
          );
        }
        imageUrl = uploadImageResult.getOrElse(() => "");
      }

      final Map<String, dynamic> firestoreData = {
        "fields": {
          UserModel.emailEndPoint: FirestoreMapper.firestoreValue(user.email),
          UserModel.firstnameEndPoint: FirestoreMapper.firestoreValue(
            user.firstname,
          ),
          UserModel.lastnameEndPoint: FirestoreMapper.firestoreValue(
            user.lastname,
          ),
          UserModel.phoneEndPoint: FirestoreMapper.firestoreValue(user.phone),
          UserModel.idEndPoint: FirestoreMapper.firestoreValue(
            loginModel.createdId,
          ),
          UserModel.pinEndPoint: FirestoreMapper.firestoreValue(null),
          UserModel.countryKeyEndPoint: FirestoreMapper.firestoreValue(
            user.countryKey,
          ),
          UserModel.countryCodeEndPoint: FirestoreMapper.firestoreValue(
            user.countryCode,
          ),
          UserModel.imageEndPoint: FirestoreMapper.firestoreValue(imageUrl),
          UserModel.latEndPoint: FirestoreMapper.firestoreValue(user.lat),
          UserModel.lngEndPoint: FirestoreMapper.firestoreValue(user.lng),
          UserModel.writtenLocationEndPoint: FirestoreMapper.firestoreValue(
            user.writtenLocation,
          ),
        },
      };

      final Either<Failure, Response> createDocumentResult =
          await remoteDataSourceAbstraction.createDocumentUser(
            accessToken: loginModel.accessToken,
            userId: loginModel.createdId,
            data: firestoreData,
            cancelToken: cancelToken,
          );

      return createDocumentResult.fold(
        (Failure failure) async {
          return Left(
            await _compensateCreatedAccount(
              loginModel: loginModel,
              imagePath: imagePath,
              originalFailure: failure,
            ),
          );
        },
        (_) {
          final LoginOrSignUpResultEntity loginOrSignUpResultEntity =
              LoginOrSignUpResultEntity(
                accessToken: loginModel.accessToken,
                refreshToken: loginModel.refreshToken,
                createdId: loginModel.createdId,
                imageUrl: imageUrl,
              );

          return Right(loginOrSignUpResultEntity);
        },
      );
    });
  }
}
