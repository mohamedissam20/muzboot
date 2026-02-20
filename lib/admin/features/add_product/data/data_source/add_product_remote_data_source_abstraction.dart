import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';

abstract class AddProductRemoteDataSourceAbstraction{
  Future<List<String>> getCategories({required String partitionId,required String brandId,required CancelToken cancelToken});
  Future<List<String>> getBrandProductsNames({required String partitionId,required String brandId,required CancelToken cancelToken});
  Future<Unit> submitProduct({required ProductModel productModel,required List<File> images,required CancelToken cancelToken});
}