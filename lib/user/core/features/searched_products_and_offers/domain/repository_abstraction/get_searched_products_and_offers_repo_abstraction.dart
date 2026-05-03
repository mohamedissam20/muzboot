import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class GetSearchedProductsAndOffersRepoAbstraction {
  Future<Either<Failure, List<dynamic>>> getSearchedProductsAndOffers({
    required String searchText,
    required CancelToken cancelToken,
  });
}
