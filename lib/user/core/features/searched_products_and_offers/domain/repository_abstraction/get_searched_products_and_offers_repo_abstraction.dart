import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class GetSearchedProductsAndOffersRepoAbstraction {
  Future<Either<AppError, List<dynamic>>> getSearchedProductsAndOffers({
    required String searchText,
    required CancelToken cancelToken,
  });
}
