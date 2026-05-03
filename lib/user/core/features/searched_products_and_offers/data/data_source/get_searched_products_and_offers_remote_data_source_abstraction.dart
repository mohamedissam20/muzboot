import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:dio/dio.dart';

abstract class GetSearchedProductsAndOffersRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> searchProducts({
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> searchOffers({
    required String searchText,
    required CancelToken cancelToken,
  });
}
