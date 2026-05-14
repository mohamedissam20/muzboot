import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failures.dart';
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
  Future<Either<Failure, List<dynamic>>> getSearchedProductsAndOffers({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final results = await Future.wait([
      remoteDataSourceAbstraction.searchProducts(
        searchText: searchText,
        cancelToken: cancelToken,
      ),
      remoteDataSourceAbstraction.searchOffers(
        searchText: searchText,
        cancelToken: cancelToken,
      ),
    ]);

    if (cancelToken.isCancelled) return Right([]);

    final productsEither = results[0];
    final offersEither = results[1];

    if (productsEither.isLeft()) {
      final Failure failure = productsEither.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    }

    if (offersEither.isLeft()) {
      final Failure failure = offersEither.swap().getOrElse(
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

    final List<Either<Failure, OfferWithRealProductsValues>> offersResult =
        await Future.wait(
          offersList.map((offer) async {
            return await sharedRepositoryImplementationMethods.fetchOffer(
              partition: offer.offerPartition.partitionId,
              brand: offer.offerBrand.brandId!,
              offerId: offer.offerId!,
              cancelToken: cancelToken,
            );
          }).toList(),
        );

    final List<OfferWithRealProductsValues> offerItems = [];
    final List<FetchOfferFailure> offerFailures = [];

    for (final element in offersResult) {
      if (element.isRight()) {
        final OfferWithRealProductsValues offerItem = element.getOrElse(
          () => throw Exception(),
        );
        offerItems.add(offerItem);
      } else if (element.isLeft()) {
        final Failure failure = element.swap().getOrElse(
          () => throw Exception(),
        );
        if (failure is FetchOfferFailure) {
          offerFailures.add(failure);
        } else {
          return Left(failure);
        }
      }
    }

    final List all = [...productItems, ...offerItems, ...offerFailures];

    return Right(all);
  }
}
