import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/failures/dio_failures.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_product_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/real_values_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_banners_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_partitions_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_top_rated_use_case.dart';

import '../../../../../shared/app_constants.dart';
import '../../../../../shared/features/get_item/domain/use_cases/get_offer_use_case.dart';
import '../../../../../shared/features/get_item/domain/use_cases/get_product_use_case.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/banner/banner_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_entity.dart';
import '../../../../../shared/shared_entities_and_models/banner/banners_with_real_offer_values.dart';
import 'home_states.dart';

class HomeCubit extends Cubit<HomeStates>{

  final GetBannersUseCase getBannersUseCase;
  final GetPartitionsUseCase getPartitionsUseCase;
  final GetTopRatedUseCase getTopRatedUseCase;
  final GetProductUseCase getProductUseCase;
  final GetOfferUseCase getOfferUseCase;

  HomeCubit({
    required this.getBannersUseCase,
    required this.getPartitionsUseCase,
    required this.getTopRatedUseCase,
    required this.getProductUseCase,
    required this.getOfferUseCase,
  }) : super(HomeStates.initial());


  CancelToken? getBannersCancelToken;
  void cancelGetBrandsToken()=> getBannersCancelToken?.cancel();

  List<CancelToken> getBannerOffersCancelToken = [];
  void cancelGetBannerOffersToken(){
    for(final CancelToken cancelToken in getBannerOffersCancelToken){
      cancelToken.cancel();
    }
  }

  Map<String,List<CancelToken>> getBannerOfferProductsCancelToken = {};
  void cancelGetBannerOfferProductsToken(){
    for (final MapEntry<String, List<CancelToken>> entry in getBannerOfferProductsCancelToken.entries) {
      for (final CancelToken cancelToken in entry.value) {
        cancelToken.cancel();
      }
    }
  }

  CancelToken? getPartitionsCancelToken;
  void cancelGetPartitionsToken()=> getPartitionsCancelToken?.cancel();

  CancelToken? getTopRatedCancelToken;
  void cancelGetTopRatedToken()=> getTopRatedCancelToken?.cancel();

  List<CancelToken> getTopRatedProductCancelToken = [];
  void cancelGetTopRatedProductToken(){
    for(final CancelToken cancelToken in getTopRatedProductCancelToken){
      cancelToken.cancel();
    }
  }

  List<CancelToken> getTopRatedOfferCancelToken = [];
  void cancelGetTopRatedOfferToken(){
    for(final CancelToken cancelToken in getTopRatedOfferCancelToken){
      cancelToken.cancel();
    }
  }

  Map<String,List<CancelToken>> getTopRatedOfferProductsCancelToken = {};
  void cancelGetTopRatedOfferProductsToken(){
    for (final MapEntry<String, List<CancelToken>> entry in getTopRatedOfferProductsCancelToken.entries) {
      for (final CancelToken cancelToken in entry.value) {
        cancelToken.cancel();
      }
    }
  }

  @override
  void emit(HomeStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelGetBrandsToken();
    cancelGetBannerOffersToken();
    cancelGetBannerOfferProductsToken();
    cancelGetPartitionsToken();
    cancelGetTopRatedToken();
    cancelGetTopRatedProductToken();
    cancelGetTopRatedOfferToken();
    cancelGetTopRatedOfferProductsToken();
    return super.close();
  }

  List<BannersWithRealOfferValues> banners = [];
  List<PartitionEntity> partitions = [];
  List<RealValuesAbstractClass> topRated = [];

  Future<void> getHomeScreenData() async {
    emit(state.copyWith(loadingState: Loading()));

    Failure? anyFailure;

    await Future.wait([
      _loadBanners((f) => anyFailure ??= f),
      _loadPartitions((f) => anyFailure ??= f),
      _loadTopRated((f) => anyFailure ??= f),
    ]);

    if (anyFailure != null) {
      return emit(
        state.copyWith(
          loadingState: FailureLoading(anyFailure!.message),
        ),
      );
    }

    emit(state.copyWith(loadingState: SuccessfulLoading()));
  }

  Future<void> _loadBanners(void Function(Failure) setFailure)
  async {
    bool isThereAnyError = false;

    banners = [];

    getBannersCancelToken?.cancel();
    getBannersCancelToken = CancelToken();

    final Either<Failure,List<BannerEntity>> gettingBanners = await getBannersUseCase.call(
      accessToken: AppConstants.accessToken,
      cancelToken: getBannersCancelToken!,
    );

    cancelGetBrandsToken();

    if (gettingBanners.isLeft())
    {
      final failure = gettingBanners.swap().getOrElse(() => throw Exception());
      setFailure(failure);
      return ;
    }
    else
    {
      final List<BannerEntity> bannersResult = gettingBanners.getOrElse(() => throw Exception());

      final List<BannersWithRealOfferValues?> finalBanners = await Future.wait(bannersResult.map((banner) async {

        if(isThereAnyError) return null;

        final CancelToken ct = CancelToken();
        getBannerOffersCancelToken.add(ct);

        final getBannerOfferResult = await getOfferUseCase.call(
          accessToken: AppConstants.accessToken,
          offerAddressHeadersEntity: banner.bannerOffer,
          cancelToken: ct,
        );

        if (getBannerOfferResult.isLeft()) {

          final failure = getBannerOfferResult.swap().getOrElse(() => throw Exception());
          if (failure is DocumentNotFoundFailure)
          {
            return null;
          }
          else
          {
            isThereAnyError = true;
            setFailure(failure);
            return null;
          }
        }
        else
        {
          final OfferEntity offer = getBannerOfferResult.getOrElse(() => throw Exception());
          List<CancelToken> temp = [];
          final List<OfferProductWithRealProductsValues?> realProducts = await Future.wait(
            offer.offerProducts.map((op) async {
              final ct = CancelToken();
              temp.add(ct);
              getBannerOfferProductsCancelToken.addAll({offer.offerId! : temp});

              if(isThereAnyError) return null;
              final productRes = await getProductUseCase.call(
                accessToken: AppConstants.accessToken,
                productAddressHeadersEntity: op.productAddressHeadersEntity,
                cancelToken: ct,
              );

              if (productRes.isLeft())
              {

                final failure = productRes.swap().getOrElse(() => throw Exception());
                if (failure is DocumentNotFoundFailure)
                {
                  return null;
                }
                else
                {
                  isThereAnyError = true;
                  setFailure(failure);
                  return null;
                }
              }
              else
              {
                final ProductEntity product = productRes.getOrElse(() => throw Exception());

                ProductEntity updatedProduct = product.copyWith(
                  productSpecifies: op.productSpecifies,
                  productAdditions: op.productAdditions,
                );

                return OfferProductWithRealProductsValues(
                  offerProduct: updatedProduct,
                  offerProductOfferPieces: op.offerProductOfferPieces,
                );
              }
            }),
          );
          cancelGetBannerOfferProductsToken();
          final cleanedProducts = realProducts.whereType<OfferProductWithRealProductsValues>().toList();

          final offerWithReal = OfferWithRealProductsValues(
            offerId: offer.offerId!,
            offerProducts: cleanedProducts,
            offerName: offer.offerName,
            offerDescription: offer.offerDescription,
            offerNewPrice: offer.offerNewPrice,
            offerExpirationDate: offer.offerExpirationDate,
            offerMaxPieces: offer.offerMaxPieces,
            offerPartition: offer.offerPartition,
            offerBrand: offer.offerBrand,
            offerFullStars: offer.offerFullStars,
            offerHalfStars: offer.offerHalfStars,
            offerEmptyStars: offer.offerEmptyStars,
          );

          return BannersWithRealOfferValues(
            bannerImage: banner.bannerImage,
            bannerOffer: offerWithReal,
          );
        }
      }));
      cancelGetBannerOffersToken();
      banners.addAll(finalBanners.whereType<BannersWithRealOfferValues>().toList());
    }
  }

  Future<void> _loadPartitions(void Function(Failure) setFailure)
  async {
    partitions = [];
    getPartitionsCancelToken?.cancel();
    getPartitionsCancelToken = CancelToken();

    final result = await getPartitionsUseCase.call(
      accessToken: AppConstants.accessToken,
      cancelToken: getPartitionsCancelToken!,
    );

    if (result.isLeft())
    {
      final failure = result.swap().getOrElse(() => throw Exception());
      return setFailure(failure);
    }
    else {
      final List<PartitionEntity> partitionsResult = result.getOrElse(() => throw Exception());
      partitions = partitionsResult;
    }
  }

  Future<void> _loadTopRated(void Function(Failure) setFailure)
  async {
    bool isThereAnyError = false;
    topRated = [];

    getTopRatedCancelToken?.cancel();
    getTopRatedCancelToken = CancelToken();

    final gettingTopRatedResult = await getTopRatedUseCase.call(
      accessToken: AppConstants.accessToken,
      cancelToken: getTopRatedCancelToken!,
    );

    cancelGetTopRatedToken();

    if (gettingTopRatedResult.isLeft())
    {
      final failure = gettingTopRatedResult.swap().getOrElse(() => throw Exception());
      return setFailure(failure);
    }
    else {
      final List<AddressHeadersAbstractClass> topRatedItems = gettingTopRatedResult.getOrElse(() => throw Exception());
      final List<RealValuesAbstractClass?> realTopRatedItems = await Future.wait(topRatedItems.map((topRatedItem)async{
        if(topRatedItem is ProductAddressHeadersEntity)
        {

          if(isThereAnyError) return null;

          final CancelToken ct = CancelToken();
          getTopRatedProductCancelToken.add(ct);

          final res = await getProductUseCase.call(
            accessToken: AppConstants.accessToken,
            productAddressHeadersEntity: topRatedItem,
            cancelToken: ct,
          );

          if (res.isLeft())
          {
            final failure = res.swap().getOrElse(() => throw Exception());
            if (failure is DocumentNotFoundFailure) {
              return null;
            }
            else{
              isThereAnyError = true;
              setFailure(failure);
              return null;
            }
          }
          else {
            final ProductEntity product = res.getOrElse(() => throw Exception());
            return ProductWithRealValues(productEntity: product);
          }
        }
        else
        {
          final offerHeader = topRatedItem as OfferAddressHeadersEntity;
          if(isThereAnyError) return null;

          final CancelToken ct = CancelToken();
          getTopRatedOfferCancelToken.add(ct);

          final offerRes = await getOfferUseCase.call(
            accessToken: AppConstants.accessToken,
            offerAddressHeadersEntity: offerHeader,
            cancelToken: ct,
          );

          if (offerRes.isLeft())
          {

            final failure = offerRes.swap().getOrElse(() => throw Exception());
            if (failure is DocumentNotFoundFailure) {
              return null;
            }
            else{
              isThereAnyError = true;
              setFailure(failure);
              return null;
            }
          }
          else {
            final OfferEntity offer = offerRes.getOrElse(() => throw Exception());
            List<CancelToken> temp = [];
            final List<OfferProductWithRealProductsValues?> realProducts = await Future.wait(
              offer.offerProducts.map((op) async {
                final ct = CancelToken();
                temp.add(ct);
                getTopRatedOfferProductsCancelToken.addAll({offer.offerId!: temp});

                if (isThereAnyError) return null;

                final productRes = await getProductUseCase.call(
                  accessToken: AppConstants.accessToken,
                  productAddressHeadersEntity: op.productAddressHeadersEntity,
                  cancelToken: ct,
                );

                if (productRes.isLeft())
                {
                  isThereAnyError = true;
                  final failure = productRes.swap().getOrElse(() => throw Exception());
                  if (failure is DocumentNotFoundFailure)
                  {
                    return null;
                  }
                  else
                  {
                    setFailure(failure);
                    return null;
                  }
                }
                else
                {
                  final ProductEntity product = productRes.getOrElse(() => throw Exception());

                  ProductEntity updatedProduct = product.copyWith(
                    productSpecifies: op.productSpecifies,
                    productAdditions: op.productAdditions,
                  );

                  return OfferProductWithRealProductsValues(
                    offerProduct: updatedProduct,
                    offerProductOfferPieces: op.offerProductOfferPieces,
                  );
                }
              }),
            );
            cancelGetTopRatedOfferProductsToken();
            final cleanedProducts = realProducts.whereType<OfferProductWithRealProductsValues>().toList();

            return OfferWithRealProductsValues(
              offerId: offer.offerId!,
              offerProducts: cleanedProducts,
              offerName: offer.offerName,
              offerDescription: offer.offerDescription,
              offerNewPrice: offer.offerNewPrice,
              offerExpirationDate: offer.offerExpirationDate,
              offerMaxPieces: offer.offerMaxPieces,
              offerPartition: offer.offerPartition,
              offerBrand: offer.offerBrand,
              offerFullStars: offer.offerFullStars,
              offerHalfStars: offer.offerHalfStars,
              offerEmptyStars: offer.offerEmptyStars,
            );
          }
        }
      }));
      cancelGetTopRatedProductToken();
      cancelGetTopRatedOfferToken();
      topRated.addAll(realTopRatedItems.whereType<RealValuesAbstractClass>().toList());
    }
  }
}