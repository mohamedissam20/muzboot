import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/get_product/data/data_source/get_product_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/get_product/network/get_product_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';

class GetProductRemoteDataSourceImplementation
    implements GetProductRemoteDataSourceAbstraction {
  final GetProductHelper getProductHelper;

  const GetProductRemoteDataSourceImplementation({
    required this.getProductHelper,
  });

  @override
  Future<ProductWithRealValues> getProduct({
    required String? accessToken,
    required ProductAddressHeadersModel productAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, ProductWithRealValues> result = await getProductHelper
        .getProduct(
          accessToken: accessToken,
          productAddressHeadersModel: productAddressHeadersModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (ProductWithRealValues productWithRealValues) => productWithRealValues,
    );
  }
}
