import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';

abstract class AddProductRepositoryAbstraction{
  Future<Either<Failure,List<String>>> getCategories({required String partitionId,required String brandId,required CancelToken cancelToken});
  Future<Either<Failure,List<String>>> getBrandProductsNames({required String partitionId,required String brandId,required CancelToken cancelToken});
  Future<Either<Failure,Unit>> submitProduct({required ProductEntity productEntity,required List<File> images,required CancelToken cancelToken});
}