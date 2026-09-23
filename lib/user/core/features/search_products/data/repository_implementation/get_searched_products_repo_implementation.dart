import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/search_products/data/data_source/get_searched_products_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/search_products/domain/repository_abstraction/get_searched_products_repo_abstraction.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

class GetSearchedProductsRepoImplementation
    implements GetSearchedProductsRepoAbstraction {
  final GetSearchedProductsRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  const GetSearchedProductsRepoImplementation({
    required this.remoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<Failure, List<ProductEntity>>> getSearchedProducts({
    required String searchText,
    required CancelToken cancelToken,
  }) async {

    final Either<Failure, Response> productsEither = await remoteDataSourceAbstraction.searchProducts(
      searchText: searchText,
      cancelToken: cancelToken,
    );

    if (cancelToken.isCancelled) return Right([]);

    if (productsEither.isLeft()) {
      final Failure failure = productsEither.swap().getOrElse(
            () => throw Exception(),
      );
      return Left(failure);
    }

    final Response products = productsEither.getOrElse(() => throw Exception());

    final List<ProductModel> productsList = [];

    for (final item in products.data) {
      if (item.containsKey("document")) {
        final doc = item["document"];
        final Map<String, dynamic> fields = doc['fields'] ?? {};
        final Map<String, dynamic> normalMapValues = fields.map(
          (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
        );
        productsList.add(ProductModel.fromJson(normalMapValues));
      }
    }

    return Right(productsList);
  }
}
