import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/add_product/data/data_source/add_product_remote_data_source_abstraction.dart';
import 'package:shopping/shared/network_services/submit_product_helper.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';

import '../../../../../user/core/failures/failure_abstract_class.dart';
import '../../../../../user/core/failures/failure_mapper.dart';

class AddProductRemoteDataSourceImplementation
    implements SubmitProductRemoteDataSourceAbstraction {
  final SubmitProductHelper submitProductHelper;

  const AddProductRemoteDataSourceImplementation({
    required this.submitProductHelper,
  });

  @override
  Future<Unit> submitProduct({
    required ProductModel productModel,
    required List<File> images,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Unit> result = await submitProductHelper
        .submitProduct(
          accessToken: null,
          productModel: productModel,
          images: images,
          cancelToken: cancelToken,
        );

    return result.fold(
      (AppError failure) => /*throw FailureMapper.toException(failure)*/ throw Exception("Failed to submit product: ${failure.message}"),
      (_) => unit,
    );
  }
}
