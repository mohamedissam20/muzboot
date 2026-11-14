import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';

import '../../domain/entities/create_account_result_entity.dart';
import '../data_source/remote/remote_data_source_abstraction.dart';
import '../models/create_account_result_model.dart';

class CreateAccountRepositoryImplementation
    implements CreateAccountRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  CreateAccountRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  Future<Either<Failure, CreateAccountResultModel>> createAuthAccount({
    required UserEntity user,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> authData = <String, dynamic>{
      'email': user.email,
      'password': password,
      'returnSecureToken': true,
    };

    Either<Failure, Response> authResult;
    try {
      authResult = await remoteDataSourceAbstraction.createAccount(
        data: authData,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (authResult.isLeft()) {
      final Failure failure = authResult.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    }

    final Response authResponse = authResult.getOrElse(() => throw Exception());
    try {
      final dynamic responseData = authResponse.data;
      if (responseData is! Map<String, dynamic>) {
        throw const FormatException('Firebase returned a non-object response');
      }
      return Right(CreateAccountResultModel.fromJson(responseData));
    } catch (error, stackTrace) {
      final Failure invalidResponseFailure = InvalidResponseFailure(
        message: 'Firebase returned an invalid account creation response',
        rawError: error,
        stackTrace: stackTrace,
      );
      final dynamic responseData = authResponse.data;
      final dynamic partialAccessToken = responseData is Map<String, dynamic>
          ? responseData[CreateAccountResultModel.accessTokenEndPoint]
          : null;

      if (partialAccessToken is String &&
          partialAccessToken.trim().isNotEmpty) {
        Either<Failure, Response> partialAccountCleanupResult;
        try {
          partialAccountCleanupResult = await remoteDataSourceAbstraction
              .deleteAuthAccount(
                accessToken: partialAccessToken.trim(),
                cancelToken: CancelToken(),
              );
        } catch (cleanupError, cleanupStackTrace) {
          partialAccountCleanupResult = Left(
            FailureMapper.fromObject(cleanupError, cleanupStackTrace),
          );
        }

        if (partialAccountCleanupResult.isLeft()) {
          final Failure cleanupFailure = partialAccountCleanupResult
              .swap()
              .getOrElse(() => throw Exception());
          return Left(
            compensationFailure(invalidResponseFailure, <Failure>[
              cleanupFailure,
            ]),
          );
        }
      }

      return Left(invalidResponseFailure);
    }
  }

  Future<Either<Failure, String>> uploadAccountImage({
    required String imagePath,
    required File image,
    required CreateAccountResultModel account,
    required CancelToken cancelToken,
  }) async {
    Either<Failure, String> imageUploadResult;
    try {
      imageUploadResult = await remoteDataSourceAbstraction.uploadUserImage(
        fullPath: imagePath,
        image: image,
        cancelToken: cancelToken,
        accessToken: account.accessToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (imageUploadResult.isLeft()) {
      final Failure failure = imageUploadResult.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    }

    final String uploadedImageUrl = imageUploadResult.getOrElse(
      () => throw Exception(),
    );
    if (uploadedImageUrl.trim().isEmpty) {
      return Left(
        InvalidResponseFailure(
          message: 'Avatar upload returned an empty URL',
          rawError: const FormatException('Avatar URL is empty'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    return Right(uploadedImageUrl.trim());
  }

  Future<Either<Failure, Unit>> createProfileDocument({
    required UserEntity user,
    required CreateAccountResultModel account,
    required String? imageUrl,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> firestoreData = <String, dynamic>{
      'fields': <String, dynamic>{
        UserModel.emailEndPoint: FirestoreMapper.firestoreValue(user.email),
        UserModel.firstnameEndPoint: FirestoreMapper.firestoreValue(
          user.firstname,
        ),
        UserModel.lastnameEndPoint: FirestoreMapper.firestoreValue(
          user.lastname,
        ),
        UserModel.phoneEndPoint: FirestoreMapper.firestoreValue(user.phone),
        UserModel.idEndPoint: FirestoreMapper.firestoreValue(account.createdId),
        UserModel.pinEndPoint: FirestoreMapper.firestoreValue(null),
        UserModel.countryKeyEndPoint: FirestoreMapper.firestoreValue(
          user.countryKey,
        ),
        UserModel.countryCodeEndPoint: FirestoreMapper.firestoreValue(
          user.countryCode,
        ),
        UserModel.countryEndPoint: FirestoreMapper.firestoreValue(user.country),
        UserModel.cityEndPoint: FirestoreMapper.firestoreValue(user.city),
        UserModel.imageEndPoint: FirestoreMapper.firestoreValue(imageUrl),
        UserModel.latEndPoint: FirestoreMapper.firestoreValue(user.lat),
        UserModel.lngEndPoint: FirestoreMapper.firestoreValue(user.lng),
        UserModel.writtenLocationEndPoint: FirestoreMapper.firestoreValue(
          user.writtenLocation,
        ),
      },
    };

    Either<Failure, Response> documentResult;
    try {
      documentResult = await remoteDataSourceAbstraction.createDocumentUser(
        accessToken: account.accessToken,
        userId: account.createdId,
        data: firestoreData,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (documentResult.isLeft()) {
      final Failure failure = documentResult.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    }

    return const Right(unit);
  }

  Future<Failure> compensateCreatedAccount({
    required CreateAccountResultModel account,
    required String? imagePath,
    required Failure originalFailure,
    bool documentMayExist = false,
  }) async {
    final CancelToken cleanupCancelToken = CancelToken();
    final List<Failure> cleanupFailures = <Failure>[];

    if (documentMayExist) {
      Either<Failure, Response> documentCleanupResult;
      try {
        documentCleanupResult = await remoteDataSourceAbstraction
            .deleteDocumentUser(
              accessToken: account.accessToken,
              userId: account.createdId,
              cancelToken: cleanupCancelToken,
            );
      } catch (error, stackTrace) {
        documentCleanupResult = Left(
          FailureMapper.fromObject(error, stackTrace),
        );
      }

      if (documentCleanupResult.isLeft()) {
        final Failure failure = documentCleanupResult.swap().getOrElse(
          () => throw Exception(),
        );
        if (failure is! NotFoundFailure) cleanupFailures.add(failure);
      }
    }

    if (imagePath != null) {
      Either<Failure, Unit> imageCleanupResult;
      try {
        imageCleanupResult = await remoteDataSourceAbstraction.deleteUserImage(
          fullPath: imagePath,
          accessToken: account.accessToken,
          cancelToken: cleanupCancelToken,
        );
      } catch (error, stackTrace) {
        imageCleanupResult = Left(FailureMapper.fromObject(error, stackTrace));
      }

      if (imageCleanupResult.isLeft()) {
        final Failure failure = imageCleanupResult.swap().getOrElse(
          () => throw Exception(),
        );
        cleanupFailures.add(failure);
      }
    }

    Either<Failure, Response> authCleanupResult;
    try {
      authCleanupResult = await remoteDataSourceAbstraction.deleteAuthAccount(
        accessToken: account.accessToken,
        cancelToken: cleanupCancelToken,
      );
    } catch (error, stackTrace) {
      authCleanupResult = Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (authCleanupResult.isLeft()) {
      final Failure failure = authCleanupResult.swap().getOrElse(
        () => throw Exception(),
      );
      cleanupFailures.add(failure);
    }

    if (cleanupFailures.isNotEmpty) {
      return compensationFailure(originalFailure, cleanupFailures);
    }
    return originalFailure;
  }

  Failure compensationFailure(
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
            (Failure failure) => <String, Object?>{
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
    final Either<Failure, CreateAccountResultModel> authResult =
        await createAuthAccount(
          user: user,
          password: password,
          cancelToken: cancelToken,
        );
    if (authResult.isLeft()) {
      final Failure failure = authResult.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    }
    final CreateAccountResultModel account = authResult.getOrElse(
      () => throw Exception(),
    );

    String? imageUrl;
    String? imagePath;
    if (image != null) {
      final String currentImagePath =
          '${ServerEndPoints.userImageEndPoint}/${account.createdId}/${ServerEndPoints.userImageFolder}/${path.basename(image.path)}';
      imagePath = currentImagePath;
      final Either<Failure, String> imageResult = await uploadAccountImage(
        imagePath: currentImagePath,
        image: image,
        account: account,
        cancelToken: cancelToken,
      );

      if (imageResult.isLeft()) {
        final Failure failure = imageResult.swap().getOrElse(
          () => throw Exception(),
        );
        return Left(
          await compensateCreatedAccount(
            account: account,
            imagePath: currentImagePath,
            originalFailure: failure,
          ),
        );
      }
      imageUrl = imageResult.getOrElse(() => throw Exception());
    }

    final Either<Failure, Unit> profileResult = await createProfileDocument(
      user: user,
      account: account,
      imageUrl: imageUrl,
      cancelToken: cancelToken,
    );
    if (profileResult.isLeft()) {
      final Failure failure = profileResult.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(
        await compensateCreatedAccount(
          account: account,
          imagePath: imagePath,
          originalFailure: failure,
          documentMayExist: true,
        ),
      );
    }

    return Right(account.toEntity(imageUrl: imageUrl));
  }
}
