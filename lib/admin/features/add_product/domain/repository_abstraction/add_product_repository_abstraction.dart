import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';

abstract class SubmitProductRepositoryAbstraction {
  Future<Either<AppError, Unit>> submitProduct({
    required ProductEntity productEntity,
    required List<File> images,
    required CancelToken cancelToken,
  });
}
