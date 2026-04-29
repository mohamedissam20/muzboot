import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../user/core/failures/failure_abstract_class.dart';
import '../../../../../user/core/features/item/domain/entities/product_entities/product_entity.dart';
import '../repository_abstraction/add_product_repository_abstraction.dart';

class SubmitProductUseCase {
  final SubmitProductRepositoryAbstraction repositoryAbstraction;
  const SubmitProductUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, Unit>> call({
    required ProductEntity productEntity,
    required List<File> images,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.submitProduct(
    productEntity: productEntity,
    images: images,
    cancelToken: cancelToken,
  );
}
