import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import '../data_source/get_user_data_remote_data_source_abstraction.dart';

class GetUserDataRepositoryImplementation
    extends GetUserDataRepositoryAbstraction {
  final GetUserDataRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  GetUserDataRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, UserEntity>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction.getUser(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );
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

      final Map<String, dynamic> fields = {};
      for (final entry in rawFields.entries) {
        if (entry.key is! String || entry.value is! Map) {
          throw const FormatException(
            'Firestore returned an invalid user field',
          );
        }
        fields[entry.key as String] = FirestoreMapper.fromFirestoreValue(
          Map<String, dynamic>.from(entry.value as Map),
        );
      }

      return Right(UserModel.fromJson(fields).toEntity());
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

  @override
  Future<Either<Failure, List<ProductAddressHeadersEntity>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction.getLikes(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );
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

      final List<ProductAddressHeadersEntity> likes = [];
      for (final document in rawDocuments) {
        if (document is! Map || document['fields'] is! Map) {
          throw const FormatException(
            'Firestore returned an invalid like document',
          );
        }

        final Map<String, dynamic> rawFields = Map<String, dynamic>.from(
          document['fields'] as Map,
        );
        final Map<String, dynamic> fields = {};
        for (final entry in rawFields.entries) {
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
}
