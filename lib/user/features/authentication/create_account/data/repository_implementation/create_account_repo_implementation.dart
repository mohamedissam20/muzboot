import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';

import '../../domain/entities/create_account_result_entity.dart';
import '../data_source/remote/remote_data_source_abstraction.dart';
import '../models/create_account_result_model.dart';

class CreateAccountRepoImplementation implements CreateAccountRepoAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  CreateAccountRepoImplementation({required this.remoteDataSourceAbstraction});

  Future<Either<Failure, T>> _captureExternalCall<T>(
    Future<Either<Failure, T>> Function() call,
  ) async {
    try {
      return await call();
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Future<Failure> _compensateCreatedAccount({
    required CreateAccountResultModel loginModel,
    required String? imagePath,
    required Failure originalFailure,
    bool documentMayExist = false,
  }) async {
    final cleanupCancelToken = CancelToken();
    final cleanupFailures = <Failure>[];

    if (documentMayExist) {
      final documentCleanupResult = await _captureExternalCall<Response>(
        () => remoteDataSourceAbstraction.deleteDocumentUser(
          accessToken: loginModel.accessToken,
          userId: loginModel.createdId,
          cancelToken: cleanupCancelToken,
        ),
      );
      final documentCleanupFailure = documentCleanupResult.fold<Failure?>(
        (failure) => failure is NotFoundFailure ? null : failure,
        (_) => null,
      );
      if (documentCleanupFailure != null) {
        cleanupFailures.add(documentCleanupFailure);
      }
    }

    if (imagePath != null) {
      final imageCleanupResult = await _captureExternalCall<Unit>(
        () => remoteDataSourceAbstraction.deleteUserImage(
          fullPath: imagePath,
          accessToken: loginModel.accessToken,
          cancelToken: cleanupCancelToken,
        ),
      );
      final imageCleanupFailure = imageCleanupResult.fold<Failure?>(
        (failure) => failure,
        (_) => null,
      );
      if (imageCleanupFailure != null) {
        cleanupFailures.add(imageCleanupFailure);
      }
    }

    final authCleanupResult = await _captureExternalCall<Response>(
      () => remoteDataSourceAbstraction.deleteAuthAccount(
        accessToken: loginModel.accessToken,
        cancelToken: cleanupCancelToken,
      ),
    );
    final authCleanupFailure = authCleanupResult.fold<Failure?>(
      (failure) => failure,
      (_) => null,
    );
    if (authCleanupFailure != null) {
      cleanupFailures.add(authCleanupFailure);
    }

    if (cleanupFailures.isNotEmpty) {
      return _compensationFailure(originalFailure, cleanupFailures);
    }
    return originalFailure;
  }

  Failure _compensationFailure(
    Failure originalFailure,
    List<Failure> cleanupFailures,
  ) => UnknownFailure(
    message:
        '${originalFailure.message} Automatic account cleanup did not finish; please contact support.',
    rawError: <String, Object?>{
      'originalFailure': <String, Object?>{
        'message': originalFailure.message,
        'code': originalFailure.code,
        'error': originalFailure.rawError,
        'stackTrace': originalFailure.stackTrace,
      },
      'cleanupErrors': cleanupFailures
          .map(
            (failure) => <String, Object?>{
              'message': failure.message,
              'code': failure.code,
              'error': failure.rawError,
              'stackTrace': failure.stackTrace,
            },
          )
          .toList(),
    },
    stackTrace: cleanupFailures.first.stackTrace,
  );

  @override
  Future<Either<Failure, CreateAccountResultEntity>> createAccount({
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

    final result = await _captureExternalCall<Response>(
      () => remoteDataSourceAbstraction.createAccount(
        data: authData,
        cancelToken: cancelToken,
      ),
    );
    return result.fold((error) => Left(error), (Response response) async {
      late final CreateAccountResultModel loginModel;
      try {
        final responseData = response.data;
        if (responseData is! Map<String, dynamic>) {
          throw const FormatException(
            'Firebase returned a non-object response',
          );
        }
        loginModel = CreateAccountResultModel.fromJson(responseData);
      } catch (error, stackTrace) {
        final invalidResponseFailure = InvalidResponseFailure(
          message: 'Firebase returned an invalid account creation response',
          rawError: error,
          stackTrace: stackTrace,
        );
        final responseData = response.data;
        final partialAccessToken = responseData is Map<String, dynamic>
            ? responseData[CreateAccountResultModel.accessTokenEndPoint]
            : null;

        if (partialAccessToken is String &&
            partialAccessToken.trim().isNotEmpty) {
          final cleanupResult = await _captureExternalCall<Response>(
            () => remoteDataSourceAbstraction.deleteAuthAccount(
              accessToken: partialAccessToken.trim(),
              cancelToken: CancelToken(),
            ),
          );
          final cleanupFailure = cleanupResult.fold<Failure?>(
            (failure) => failure,
            (_) => null,
          );
          if (cleanupFailure != null) {
            return Left(
              _compensationFailure(invalidResponseFailure, [cleanupFailure]),
            );
          }
        }

        return Left(invalidResponseFailure);
      }

      String? imageUrl;
      String? imagePath;

      if (image != null) {
        final String currentImagePath =
            '${ServerEndPoints.userImageEndPoint}/${loginModel.createdId}/${ServerEndPoints.userImageFolder}/${path.basename(image.path)}';
        imagePath = currentImagePath;
        final Either<Failure, String> uploadImageResult =
            await _captureExternalCall<String>(
              () => remoteDataSourceAbstraction.uploadUserImage(
                fullPath: currentImagePath,
                image: image,
                cancelToken: cancelToken,
                accessToken: loginModel.accessToken,
              ),
            );

        final Failure? uploadFailure = uploadImageResult.fold<Failure?>(
          (failure) => failure,
          (_) => null,
        );
        if (uploadFailure != null) {
          return Left(
            await _compensateCreatedAccount(
              loginModel: loginModel,
              imagePath: currentImagePath,
              originalFailure: uploadFailure,
            ),
          );
        }
        final String uploadedImageUrl = uploadImageResult.getOrElse(
          () => throw StateError('Expected an avatar URL after upload success'),
        );
        if (uploadedImageUrl.trim().isEmpty) {
          final Failure failure = InvalidResponseFailure(
            message: 'Avatar upload returned an empty URL',
            rawError: const FormatException('Avatar URL is empty'),
            stackTrace: StackTrace.current,
          );
          return Left(
            await _compensateCreatedAccount(
              loginModel: loginModel,
              imagePath: currentImagePath,
              originalFailure: failure,
            ),
          );
        }
        imageUrl = uploadedImageUrl.trim();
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
          UserModel.countryEndPoint: FirestoreMapper.firestoreValue(
            user.country,
          ),
          UserModel.cityEndPoint: FirestoreMapper.firestoreValue(user.city),
          UserModel.imageEndPoint: FirestoreMapper.firestoreValue(imageUrl),
          UserModel.latEndPoint: FirestoreMapper.firestoreValue(user.lat),
          UserModel.lngEndPoint: FirestoreMapper.firestoreValue(user.lng),
          UserModel.writtenLocationEndPoint: FirestoreMapper.firestoreValue(
            user.writtenLocation,
          ),
        },
      };

      final Either<Failure, Response> createDocumentResult =
          await _captureExternalCall<Response>(
            () => remoteDataSourceAbstraction.createDocumentUser(
              accessToken: loginModel.accessToken,
              userId: loginModel.createdId,
              data: firestoreData,
              cancelToken: cancelToken,
            ),
          );

      return createDocumentResult.fold((Failure failure) async {
        return Left(
          await _compensateCreatedAccount(
            loginModel: loginModel,
            imagePath: imagePath,
            originalFailure: failure,
            documentMayExist: true,
          ),
        );
      }, (_) => Right(loginModel.toEntity(imageUrl: imageUrl)));
    });
  }
}
