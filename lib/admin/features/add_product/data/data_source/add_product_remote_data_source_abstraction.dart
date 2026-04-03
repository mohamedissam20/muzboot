import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';

abstract class SubmitProductRemoteDataSourceAbstraction {
  Future<Unit> submitProduct({
    required ProductModel productModel,
    required List<File> images,
    required CancelToken cancelToken,
  });
}
