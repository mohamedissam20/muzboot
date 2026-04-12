import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../user/core/features/item/data/models/product_models/product_model.dart';

abstract class SubmitProductRemoteDataSourceAbstraction {
  Future<Unit> submitProduct({
    required ProductModel productModel,
    required List<File> images,
    required CancelToken cancelToken,
  });
}
