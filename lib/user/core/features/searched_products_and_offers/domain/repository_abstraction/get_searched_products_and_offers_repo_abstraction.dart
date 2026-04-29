import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

abstract class GetSearchedProductsAndOffersRepoAbstraction {
  Future<Either<AppError, List<RealValuesAbstractClass>>>
  getSearchedProductsAndOffers({
    required String searchText,
    required CancelToken cancelToken,
  });
}
