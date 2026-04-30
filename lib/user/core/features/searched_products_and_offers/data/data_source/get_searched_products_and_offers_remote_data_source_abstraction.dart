import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:dio/dio.dart';

abstract class GetSearchedProductsAndOffersRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> searchProducts({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> searchOffers({
    required String searchText,
    required CancelToken cancelToken,
  });
}
