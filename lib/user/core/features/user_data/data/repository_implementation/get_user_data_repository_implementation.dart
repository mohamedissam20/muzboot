import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/user_data/data/data_source/get_user_data_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../domain/repository_abstraction/get_user_data_repository_abstraction.dart';

class GetUserDataRepositoryImplementation
    extends GetUserDataRepositoryAbstraction {
  static const int storageListingLimit = 100;

  final GetUserDataRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  GetUserDataRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, UserDataEntity>> getUserData({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, UserEntity> userResult = await getUserProfile(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );

    if (userResult.isLeft()) {
      final Failure failure = userResult.swap().getOrElse(
        () => throw StateError('Expected a profile loading failure'),
      );
      if (failure is! NotFoundFailure) return Left(failure);

      final Either<Failure, Unit> cleanupResult = await cleanupOrphanedAccount(
        accessToken: accessToken,
        userId: userId,
        cancelToken: cancelToken,
      );
      if (cleanupResult.isLeft()) {
        return Left(
          cleanupResult.swap().getOrElse(
            () => throw StateError('Expected an orphan cleanup failure'),
          ),
        );
      }

      return Left(
        NotFoundFailure(
          message:
              'This account has no profile and was cleaned up. Please create a new account.',
          code: failure.code,
          rawError: failure.rawError,
          stackTrace: failure.stackTrace ?? StackTrace.current,
        ),
      );
    }

    final UserEntity user = userResult.getOrElse(
      () => throw StateError('Expected a user profile'),
    );
    final Either<Failure, List<ProductAddressHeadersEntity>> likesResult =
        await loadLikes(
          accessToken: accessToken,
          userId: userId,
          cancelToken: cancelToken,
        );
    if (likesResult.isLeft()) {
      return Left(
        likesResult.swap().getOrElse(
          () => throw StateError('Expected a favorites loading failure'),
        ),
      );
    }

    final List<ProductAddressHeadersEntity> likes = likesResult.getOrElse(
      () => throw StateError('Expected favorites data'),
    );
    return Right(UserDataEntity(userEntity: user, likes: likes));
  }

  @override
  Future<Either<Failure, UserEntity>> getUserProfile({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    if (userId.trim().isEmpty) {
      return Left(
        InvalidResponseFailure(
          message: 'Cannot load a user profile without a user id',
          rawError: StateError('The requested user id is empty'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, Response> result;
    try {
      result = await remoteDataSourceAbstraction.getUser(
        accessToken: accessToken,
        userId: userId,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a user loading failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a user response'),
    );
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException(
          'Firestore returned a non-object user document',
        );
      }

      final Object? rawFields = responseData['fields'];
      if (rawFields is! Map) {
        throw const FormatException(
          'Firestore user document is missing fields',
        );
      }

      final Map<String, dynamic> fields = <String, dynamic>{};
      for (final MapEntry<Object?, Object?> entry in rawFields.entries) {
        if (entry.key is! String || entry.value is! Map) {
          throw const FormatException(
            'Firestore returned an invalid user field',
          );
        }
        fields[entry.key as String] = FirestoreMapper.fromFirestoreValue(
          Map<String, dynamic>.from(entry.value as Map),
        );
      }

      final UserEntity user = UserModel.fromJson(fields).toEntity();
      if (user.id != null && user.id != userId) {
        throw const FormatException(
          'Firestore user id does not match its document path',
        );
      }
      return Right(user.copyWith(id: userId));
    } on Failure catch (failure, stackTrace) {
      return Left(FailureMapper.fromObject(failure, stackTrace));
    } catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: 'Firestore returned an invalid user document',
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  Future<Either<Failure, List<ProductAddressHeadersEntity>>> loadLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result;
    try {
      result = await remoteDataSourceAbstraction.getLikes(
        accessToken: accessToken,
        userId: userId,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a likes loading failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a likes response'),
    );
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException(
          'Firestore returned a non-object likes response',
        );
      }

      final Object? rawDocuments = responseData['documents'];
      if (rawDocuments == null) return const Right([]);
      if (rawDocuments is! List) {
        throw const FormatException('Firestore returned an invalid likes list');
      }

      final List<ProductAddressHeadersEntity> likes =
          <ProductAddressHeadersEntity>[];
      for (final Object? document in rawDocuments) {
        if (document is! Map || document['fields'] is! Map) {
          throw const FormatException(
            'Firestore returned an invalid like document',
          );
        }

        final Map<String, dynamic> rawFields = Map<String, dynamic>.from(
          document['fields'] as Map,
        );
        final Map<String, dynamic> fields = <String, dynamic>{};
        for (final MapEntry<String, dynamic> entry in rawFields.entries) {
          if (entry.value is! Map) {
            throw const FormatException(
              'Firestore returned an invalid like field',
            );
          }
          fields[entry.key] = FirestoreMapper.fromFirestoreValue(
            Map<String, dynamic>.from(entry.value as Map),
          );
        }
        likes.add(ProductAddressHeadersModel.fromJson(fields).toEntity());
      }

      return Right(likes);
    } on Failure catch (failure, stackTrace) {
      return Left(FailureMapper.fromObject(failure, stackTrace));
    } catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: 'Firestore returned invalid favorite data',
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  Future<Either<Failure, Unit>> cleanupOrphanedAccount({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> imageCleanupResult =
        await deleteOrphanedAccountImages(
          accessToken: accessToken,
          userId: userId,
          cancelToken: cancelToken,
        );
    if (imageCleanupResult.isLeft()) return imageCleanupResult;

    final Either<Failure, Response> deleteAccountResult;
    try {
      deleteAccountResult = await remoteDataSourceAbstraction.deleteAuthAccount(
        accessToken: accessToken,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (deleteAccountResult.isLeft()) {
      return Left(
        deleteAccountResult.swap().getOrElse(
          () => throw StateError('Expected an auth account deletion failure'),
        ),
      );
    }
    return const Right(unit);
  }

  Future<Either<Failure, Unit>> deleteOrphanedAccountImages({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<String>> listingResult = await listImageFiles(
      folderPath:
          '${ServerEndPoints.userImageEndPoint}/$userId/${ServerEndPoints.userImageFolder}',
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

    final List<String> imagePaths = listingResult.getOrElse(
      () => const <String>[],
    );
    for (final String imagePath in imagePaths) {
      final Either<Failure, Response> deleteResult;
      try {
        deleteResult = await remoteDataSourceAbstraction.deleteImage(
          fullPath: imagePath,
          accessToken: accessToken,
          cancelToken: cancelToken,
        );
      } catch (error, stackTrace) {
        return Left(FailureMapper.fromObject(error, stackTrace));
      }

      if (deleteResult.isLeft()) {
        final Failure failure = deleteResult.swap().getOrElse(
          () => throw StateError('Expected an image deletion failure'),
        );
        if (failure is NotFoundFailure) continue;
        return Left(failure);
      }
    }
    return const Right(unit);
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

    final List<String> files = <String>[];
    final Set<String> folders = <String>{};
    final Set<String> listedNames = <String>{};
    int offset = 0;
    while (true) {
      final Either<Failure, Response> listingResult;
      try {
        listingResult = await remoteDataSourceAbstraction
            .listImageFolderContents(
              folderPath: folderPath,
              limit: storageListingLimit,
              offset: offset,
              accessToken: accessToken,
              cancelToken: cancelToken,
            );
      } catch (error, stackTrace) {
        return Left(FailureMapper.fromObject(error, stackTrace));
      }

      if (listingResult.isLeft()) {
        return Left(
          listingResult.swap().getOrElse(
            () => throw StateError('Expected a storage listing failure'),
          ),
        );
      }

      final Response response = listingResult.getOrElse(
        () => throw StateError('Expected a storage listing response'),
      );
      try {
        final Object? data = response.data;
        if (data is! List) {
          throw FormatException('Storage returned an invalid image listing');
        }
        for (final Object? item in data) {
          if (item is! Map || item['name'] is! String) {
            throw FormatException('Storage returned an invalid image entry');
          }

          final String name = item['name'] as String;
          if (name.isEmpty ||
              name == '.' ||
              name == '..' ||
              name.contains('/') ||
              name.contains('\\')) {
            throw FormatException('Storage returned an invalid image path');
          }
          if (!listedNames.add(name)) {
            throw FormatException('Storage returned a repeated image entry');
          }

          if (item['id'] == null) {
            folders.add(name);
          } else {
            files.add('$folderPath/$name');
          }
        }

        if (data.length < storageListingLimit) break;
        offset += data.length;
      } on Failure catch (failure, stackTrace) {
        return Left(FailureMapper.fromObject(failure, stackTrace));
      } catch (error, stackTrace) {
        return Left(
          InvalidResponseFailure(
            message: 'Storage returned invalid image listing data',
            rawError: error,
            stackTrace: stackTrace,
          ),
        );
      }
    }

    for (final String folder in folders) {
      final Either<Failure, List<String>> nestedFolderResult;
      try {
        nestedFolderResult = await listImageFiles(
          folderPath: '$folderPath/$folder',
          accessToken: accessToken,
          cancelToken: cancelToken,
          visitedFolders: visitedFolders,
        );
      } catch (error, stackTrace) {
        return Left(FailureMapper.fromObject(error, stackTrace));
      }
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
}
