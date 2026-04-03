import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_entity.dart';
import '../repository_abstraction/add_product_repository_abstraction.dart';

class SubmitProductUseCase {
  final SubmitProductRepositoryAbstraction repositoryAbstraction;
  const SubmitProductUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required ProductEntity productEntity,
    required List<File> images,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.submitProduct(
    productEntity: productEntity,
    images: images,
    cancelToken: cancelToken,
  );
}
