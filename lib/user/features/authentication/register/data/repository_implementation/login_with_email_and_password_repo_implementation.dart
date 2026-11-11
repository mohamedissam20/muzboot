import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

class LoginWithEmailAndPasswordRepoImplementation
    implements LoginWithEmailAndPasswordRepoAbstraction {
  static const int storageListingLimit = 100;

  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  LoginWithEmailAndPasswordRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "email": email,
      "password": password,
      "returnSecureToken": true,
    };

    final result = await remoteDataSourceAbstraction.loginWithEmailAndPassword(
      data: data,
      cancelToken: cancelToken,
    );

    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a sign-in response failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a sign-in response'),
    );
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Firebase returned a non-object response');
      }
      return Right(
        LoginOrSignUpResultModel.fromJson(
          Map<String, dynamic>.from(responseData),
        ).toEntity(),
      );
    } catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: 'Firebase returned an invalid sign-in response',
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  Future<Either<Failure, List<String>>> listImageFiles({
    required String folderPath,
    required String accessToken,
    required CancelToken cancelToken,
    required Set<String> visitedFolders,
  }) async {
    if (!visitedFolders.add(folderPath)) {
      return Left(
        InvalidResponseFailure(
          message: 'Storage returned a cyclic image folder listing',
          rawError: folderPath,
          stackTrace: StackTrace.current,
        ),
      );
    }

    final files = <String>[];
    final folders = <String>{};
    final listedNames = <String>{};
    var offset = 0;
    while (true) {
      final listingResult = await remoteDataSourceAbstraction
          .listImageFolderContents(
            folderPath: folderPath,
            limit: storageListingLimit,
            offset: offset,
            accessToken: accessToken,
            cancelToken: cancelToken,
          );

      if (listingResult.isLeft()) {
        final Failure failure = listingResult.swap().getOrElse(
          () => throw StateError('Expected a storage listing failure'),
        );
        return Left(failure);
      }

      final Response response = listingResult.getOrElse(
        () => throw StateError('Expected a storage listing response'),
      );
      final Object? data = response.data;
      if (data is! List) {
        return Left(
          InvalidResponseFailure(
            message: 'Storage returned an invalid image listing',
            rawError: data,
            stackTrace: StackTrace.current,
          ),
        );
      }
      for (final item in data) {
        if (item is! Map || item['name'] is! String) {
          return Left(
            InvalidResponseFailure(
              message: 'Storage returned an invalid image entry',
              rawError: item,
              stackTrace: StackTrace.current,
            ),
          );
        }

        final String name = item['name'] as String;
        if (name.isEmpty ||
            name == '.' ||
            name == '..' ||
            name.contains('/') ||
            name.contains('\\')) {
          return Left(
            InvalidResponseFailure(
              message: 'Storage returned an invalid image path',
              rawError: item,
              stackTrace: StackTrace.current,
            ),
          );
        }
        if (!listedNames.add(name)) {
          return Left(
            InvalidResponseFailure(
              message: 'Storage returned a repeated image entry',
              rawError: item,
              stackTrace: StackTrace.current,
            ),
          );
        }

        if (item['id'] == null) {
          folders.add(name);
        } else {
          files.add('$folderPath/$name');
        }
      }

      if (data.length < storageListingLimit) break;
      offset += data.length;
    }

    for (final String folder in folders) {
      final nestedFolderResult = await listImageFiles(
        folderPath: '$folderPath/$folder',
        accessToken: accessToken,
        cancelToken: cancelToken,
        visitedFolders: visitedFolders,
      );
      if (nestedFolderResult.isLeft()) {
        return Left(
          nestedFolderResult.swap().getOrElse(
            () => throw StateError('Expected a nested listing failure'),
          ),
        );
      }
      files.addAll(nestedFolderResult.getOrElse(() => const <String>[]));
    }

    return Right(files);
  }

  Future<Either<Failure, Unit>> deleteImageFolder({
    required String folderPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final listingResult = await listImageFiles(
      folderPath: folderPath,
      accessToken: accessToken,
      cancelToken: cancelToken,
      visitedFolders: <String>{},
    );
    if (listingResult.isLeft()) {
      return Left(
        listingResult.swap().getOrElse(
          () => throw StateError('Expected an image listing failure'),
        ),
      );
    }

    for (final String imagePath in listingResult.getOrElse(
      () => const <String>[],
    )) {
      final result = await remoteDataSourceAbstraction.deleteImage(
        fullPath: imagePath,
        accessToken: accessToken,
        cancelToken: cancelToken,
      );
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected an image deletion failure'),
        );
        if (failure is NotFoundFailure) continue;
        return Left(failure);
      }
    }

    return const Right(unit);
  }

  Future<Either<Failure, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> deleteAuthAccountResult =
        await remoteDataSourceAbstraction.deleteAuthAccount(
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    if (deleteAuthAccountResult.isLeft()) {
      return Left(
        deleteAuthAccountResult.swap().getOrElse(
          () => throw StateError('Expected an auth account deletion failure'),
        ),
      );
    }

    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> cleanupOrphanedAuthAccount({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    if (userId.trim().isEmpty) {
      return Left(
        InvalidResponseFailure(
          message: 'Cannot clean up an account without a user id',
          rawError: StateError('The authenticated user id is empty'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final imageCleanupResult = await deleteImageFolder(
      folderPath:
          '${ServerEndPoints.userImageEndPoint}/$userId/${ServerEndPoints.userImageFolder}',
      accessToken: accessToken,
      cancelToken: cancelToken,
    );
    if (imageCleanupResult.isLeft()) return imageCleanupResult;

    return deleteAuthAccount(
      accessToken: accessToken,
      cancelToken: cancelToken,
    );
  }
}
