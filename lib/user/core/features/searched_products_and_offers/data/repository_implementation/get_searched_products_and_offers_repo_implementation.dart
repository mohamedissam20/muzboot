import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/domain/repository_abstraction/get_searched_products_and_offers_repo_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

class GetSearchedProductsAndOffersRepoImplementation
    implements GetSearchedProductsAndOffersRepoAbstraction {
  final GetSearchedProductsAndOffersRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  const GetSearchedProductsAndOffersRepoImplementation({
    required this.remoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<AppError, List<dynamic>>> getSearchedProductsAndOffers({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final results = await Future.wait([
      remoteDataSourceAbstraction.searchProducts(
        searchText: searchText,
        cancelToken: cancelToken,
      ),
      remoteDataSourceAbstraction.searchProducts(
        searchText: searchText,
        cancelToken: cancelToken,
      ),
    ]);

    if (cancelToken.isCancelled) return Right([]);

    final productsEither = results[0];
    final offersEither = results[1];

    if (productsEither.isLeft()) {
      final AppError failure = productsEither.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    }

    if (offersEither.isLeft()) {
      final AppError failure = offersEither.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    }

    final Response products = productsEither.getOrElse(() => throw Exception());
    final Response offers = offersEither.getOrElse(() => throw Exception());

    final List<OfferModel> offersList = [];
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

    for (final item in offers.data) {
      if (item.containsKey("document")) {
        final doc = item["document"];
        final Map<String, dynamic> fields = doc['fields'] ?? {};
        final Map<String, dynamic> normalMapValues = fields.map(
          (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
        );
        offersList.add(OfferModel.fromJson(normalMapValues));
      }
    }

    final List<RealValuesAbstractClass> productItems = productsList
        .map((p) => ProductWithRealValues(productEntity: p))
        .toList();

    final List<Either<AppError, OfferWithRealProductsValues>> offersResult =
        await Future.wait(
          offersList.map((offer) async {
            return await sharedRepositoryImplementationMethods.fetchOffer(
              partition: offer.offerPartition,
              brand: offer.offerBrand,
              offerId: offer.offerId!,
              cancelToken: cancelToken,
            );
          }).toList(),
        );

    final List<OfferWithRealProductsValues> offerItems = offersResult
        .where((element) => element.isRight())
        .map((element) => element.getOrElse(() => throw Exception()))
        .toList();

    final List<AppError> offerFailures = offersResult
        .where((element) => element.isLeft())
        .map((element) => element.swap().getOrElse(() => throw Exception()))
        .toList();

    final List all = [...productItems, ...offerItems, ...offerFailures];

    return Right(all);
  }
}
