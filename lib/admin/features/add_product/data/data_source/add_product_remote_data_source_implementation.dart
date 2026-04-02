import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/add_product/data/data_source/add_product_remote_data_source_abstraction.dart';
import 'package:shopping/shared/network_services/get_brand_products_names_helper.dart';
import 'package:shopping/shared/network_services/submit_product_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/components/methods/brand_methods/get_categories/network/get_categories_helper.dart';

class AddProductRemoteDataSourceImplementation
    implements AddProductRemoteDataSourceAbstraction {
  final GetCategoriesHelper getCategoriesHelper;
  final GetBrandProductsNamesHelper getBrandProductsNamesHelper;
  final SubmitProductHelper submitProductHelper;

  const AddProductRemoteDataSourceImplementation({
    required this.getCategoriesHelper,
    required this.getBrandProductsNamesHelper,
    required this.submitProductHelper,
  });

  @override
  Future<List<String>> getBrandProductsNames({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<String>> result =
        await getBrandProductsNamesHelper.getBrandProductsNames(
          accessToken: null,
          partitionId: partitionId,
          brandId: brandId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<String> brandProductsNames) => brandProductsNames,
    );
  }

  @override
  Future<List<String>> getCategories({
    required String partitionId,
    required String brandId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<String>> result = await getCategoriesHelper
        .getCategories(
          accessToken: null,
          partitionId: partitionId,
          brandId: brandId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<String> categories) => categories,
    );
  }

  @override
  Future<Unit> submitProduct({
    required ProductModel productModel,
    required List<File> images,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await submitProductHelper
        .submitProduct(
          accessToken: null,
          productModel: productModel,
          images: images,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
