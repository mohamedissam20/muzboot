import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/shared/failures/dio_failures.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/delete_fake_like_use_case.dart';

import '../../../../../shared/app_constants.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/features/get_item/domain/use_cases/get_offer_use_case.dart';
import '../../../../../shared/features/get_item/domain/use_cases/get_product_use_case.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_entity.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_product_with_real_products_values.dart';
import '../../../../../shared/shared_entities_and_models/item/real_values_abstract_class.dart';
import 'favorite_states.dart';


class FavoriteCubit extends Cubit<FavoriteStates>{
  final GetProductUseCase getProductUseCase;
  final GetOfferUseCase getOfferUseCase;
  final DeleteFakeLikeUseCase deleteFakeLikeUseCase;
  FavoriteCubit({required this.getProductUseCase,required this.getOfferUseCase,required this.deleteFakeLikeUseCase}) : super(FavoriteStates.initial());


  CancelToken? getProductCancelToken;
  CancelToken? getOfferCancelToken;
  CancelToken? deleteFakeLikeCancelToken;

  @override
  void emit(FavoriteStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    getProductCancelToken?.cancel();
    getOfferCancelToken?.cancel();
    deleteFakeLikeCancelToken?.cancel();
    return super.close();
  }

  int fake = 0;
  Future<void> getLikedItems() async {

    if(Constants.user == null){
      return emit(state.copyWith(loadingState: SuccessfulLoading(),loadMoreButtonStatus: HideButton()));
    }

    emit(state.copyWith(loadingState: Loading(),loadMoreButtonStatus: HideButton()));

    bool? show;

    Failure? anyFailure;
    if(Constants.appCubit.state.likes.isNotEmpty)
    {
      int x = Constants.appCubit.state.likes.length >= 10 ? 10 : Constants.appCubit.state.likes.length;
      List<int> fakeLikes = [];
      List<RealValuesAbstractClass> productsAndOffersTemp = [];
      for(int i = 0 ; i < x ; i++)
      {
        if(Constants.appCubit.state.likes[productsAndOffersTemp.length + fake] is OfferAddressHeadersEntity)
        {
          final OfferAddressHeadersEntity theLikedOffer = Constants.appCubit.state.likes[productsAndOffersTemp.length + fake] as OfferAddressHeadersEntity;
          getOfferCancelToken?.cancel();
          getOfferCancelToken = CancelToken();
          final Either<Failure,OfferEntity> getOfferResult = await getOfferUseCase.call(accessToken: AppConstants.accessToken!, offerAddressHeadersEntity: theLikedOffer, cancelToken: getOfferCancelToken!);

          await getOfferResult.fold(
                  (Failure failure)async{
                if(failure is DocumentNotFoundFailure)
                {

                  deleteFakeLikeCancelToken?.cancel();
                  deleteFakeLikeCancelToken = CancelToken();

                  final Either<Failure,Unit> deleteFakeLikeResult = await deleteFakeLikeUseCase.call(accessToken: AppConstants.accessToken!, userId: Constants.user!.id!, addressHeaders: theLikedOffer, cancelToken: deleteFakeLikeCancelToken!);

                  return deleteFakeLikeResult.fold(
                        (Failure failure){
                      anyFailure = failure;
                      return emit(state.copyWith(loadingState: FailureLoading(failure.message)));
                    },
                        (_){
                      fakeLikes.add(productsAndOffersTemp.length + fake);
                      fake = fake + 1;
                      x = x+1;
                    },
                  );
                }
                else
                {
                  anyFailure = failure;
                  return emit(state.copyWith(loadingState: FailureLoading(failure.message)));
                }
              },

                  (OfferEntity offer) async {

                final List<OfferProductWithRealProductsValues> realOfferProducts = []; // ✅ تعديل (1)

                for (final op in offer.offerProducts) {
                  if (anyFailure != null) break;
                  final ProductAddressHeadersEntity headers = op.productAddressHeadersEntity;

                  getProductCancelToken?.cancel();
                  getProductCancelToken = CancelToken();

                  final Either<Failure, ProductEntity> getProductRes =
                  await getProductUseCase.call(
                    accessToken: AppConstants.accessToken!,
                    productAddressHeadersEntity: headers,
                    cancelToken: getProductCancelToken!,
                  );

                  await getProductRes.fold(
                        (Failure failure) async {
                          if(failure is DocumentNotFoundFailure)
                          {

                            deleteFakeLikeCancelToken?.cancel();
                            deleteFakeLikeCancelToken = CancelToken();

                            final Either<Failure,Unit> deleteFakeLikeResult = await deleteFakeLikeUseCase.call(accessToken: AppConstants.accessToken!, userId: Constants.user!.id!, addressHeaders: theLikedOffer, cancelToken: deleteFakeLikeCancelToken!);

                            return deleteFakeLikeResult.fold(
                                  (Failure failure){
                                anyFailure = failure;
                                return emit(state.copyWith(loadingState: FailureLoading(failure.message)));
                              },
                                  (_){
                                fakeLikes.add(productsAndOffersTemp.length + fake);
                                fake = fake + 1;
                                x = x+1;
                              },
                            );
                          }
                          else
                          {
                            anyFailure = failure;
                            return emit(state.copyWith(loadingState: FailureLoading(failure.message)));
                          }
                        },
                        (ProductEntity product) async {
                      final ProductEntity updatedProduct = product.copyWith(
                        productSpecifies: op.productSpecifies,
                        productAdditions: op.productAdditions,
                      );

                      realOfferProducts.add(
                        OfferProductWithRealProductsValues(
                          offerProduct: updatedProduct,
                          offerProductOfferPieces: op.offerProductOfferPieces,
                        ),
                      );
                    },
                  );
                }

                if (anyFailure != null) return;
                productsAndOffersTemp.add(
                  OfferWithRealProductsValues(
                    offerId: offer.offerId!,
                    offerProducts: realOfferProducts,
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
                  ),
                );
              }
          );

          if(Constants.appCubit.state.likes.length == productsAndOffersTemp.length + fake || i == x-1)
          {
            if(Constants.appCubit.state.likes.length == productsAndOffersTemp.length + fake)
            {
              show = false;
            }
            else
            {
              show = true;
            }
            i = x ;
          }

        }
        else
        {
          final ProductAddressHeadersEntity theLikedProduct = Constants.appCubit.state.likes[productsAndOffersTemp.length + fake] as ProductAddressHeadersEntity;

          getProductCancelToken?.cancel();
          getProductCancelToken = CancelToken();

          final Either<Failure,ProductEntity> getProductResult = await getProductUseCase.call(accessToken: AppConstants.accessToken!, productAddressHeadersEntity: theLikedProduct, cancelToken: getProductCancelToken!);

          await getProductResult.fold(
                (Failure failure)async{
              if(failure is DocumentNotFoundFailure)
              {

                deleteFakeLikeCancelToken?.cancel();
                deleteFakeLikeCancelToken = CancelToken();

                final Either<Failure,Unit> deleteFakeLikeResult = await deleteFakeLikeUseCase.call(accessToken: AppConstants.accessToken!, userId: Constants.user!.id!, addressHeaders: theLikedProduct, cancelToken: deleteFakeLikeCancelToken!);

                return deleteFakeLikeResult.fold(
                      (Failure failure){
                    anyFailure = failure;
                    return emit(state.copyWith(loadingState: FailureLoading(failure.message)));
                  },
                      (_){
                    fakeLikes.add(productsAndOffersTemp.length + fake);
                    fake = fake + 1;
                    x = x+1;
                  },
                );
              }
              else
              {
                anyFailure = failure;
                return emit(state.copyWith(loadingState: FailureLoading(failure.message)));
              }
            },
                (ProductEntity product){
              productsAndOffersTemp.add(ProductWithRealValues(productEntity: product));
            },
          );
          if(Constants.appCubit.state.likes.length == productsAndOffersTemp.length + fake || i == x-1)
          {
            if(Constants.appCubit.state.likes.length == productsAndOffersTemp.length + fake)
            {
              show = false;
            }
            else
            {
              show = true;
            }
            i = x ;
          }
        }
      }

      if(anyFailure != null) {
        return emit(state.copyWith(loadingState: FailureLoading(anyFailure!.message)));
      }
      else{
        for (int fakeLike in fakeLikes)
        {
          Constants.appCubit.state.likes.removeAt(fakeLike);
        }

        Constants.appCubit.emit(Constants.appCubit.state.copyWith(likedItems: productsAndOffersTemp),);

        emit(
          state.copyWith(
              loadingState: SuccessfulLoading(),
              loadMoreButtonStatus: show! ? ShowButton() : HideButton()
          ),
        );
      }
    }
    else
    {
      emit(state.copyWith(loadingState: SuccessfulLoading(),loadMoreButtonStatus: HideButton()));
    }
  }

  Future<void> loadMoreItems() async{
    emit(state.copyWith(loadMoreButtonStatus: LoadingButton()));
    bool? show;

    Failure? anyFailure;
    List<RealValuesAbstractClass> likedItemOperatingList = List<RealValuesAbstractClass>.from(Constants.appCubit.state.likedItems);

    if(Constants.appCubit.state.likes.isNotEmpty)
    {
      int x = (Constants.appCubit.state.likes.length - likedItemOperatingList.length >= 10) ? 10 : (Constants.appCubit.state.likes.length - likedItemOperatingList.length);
      if (x == 0 && Constants.appCubit.state.likes.isNotEmpty){
        return emit(state.copyWith(loadMoreButtonStatus: HideButton()));
      }
      List<int> fakeLikes = [];
      for(int i = 0 ; i < x ; i++)
      {
        if(Constants.appCubit.state.likes[likedItemOperatingList.length + fake] is OfferAddressHeadersEntity)
        {
          final OfferAddressHeadersEntity theLikedOffer = Constants.appCubit.state.likes[likedItemOperatingList.length + fake] as OfferAddressHeadersEntity;
          getOfferCancelToken?.cancel();
          getOfferCancelToken = CancelToken();
          final Either<Failure,OfferEntity> getOfferResult = await getOfferUseCase.call(accessToken: AppConstants.accessToken!, offerAddressHeadersEntity: theLikedOffer, cancelToken: getOfferCancelToken!);

          await getOfferResult.fold(
                  (Failure failure)async{
                if(failure is DocumentNotFoundFailure)
                {

                  deleteFakeLikeCancelToken?.cancel();
                  deleteFakeLikeCancelToken = CancelToken();

                  final Either<Failure,Unit> deleteFakeLikeResult = await deleteFakeLikeUseCase.call(accessToken: AppConstants.accessToken!, userId: Constants.user!.id!, addressHeaders: theLikedOffer, cancelToken: deleteFakeLikeCancelToken!);

                  return deleteFakeLikeResult.fold(
                        (Failure failure){
                      anyFailure = failure;
                      return emit(state.copyWith(loadMoreButtonStatus: ErrorButton(failure.message)));
                    },
                        (_){
                      fakeLikes.add(likedItemOperatingList.length + fake);
                      fake = fake + 1;
                      x = x+1;
                    },
                  );
                }
                else
                {
                  anyFailure = failure;
                  return emit(state.copyWith(loadMoreButtonStatus: ErrorButton(failure.message)));
                }
              },
                  (OfferEntity offer) async {

                final List<OfferProductWithRealProductsValues> realOfferProducts = [];

                for (final op in offer.offerProducts) {
                  if (anyFailure != null) break;

                  final ProductAddressHeadersEntity headers = op.productAddressHeadersEntity; // ✅ تعديل (2)

                  getProductCancelToken?.cancel();
                  getProductCancelToken = CancelToken();

                  final Either<Failure, ProductEntity> getProductRes =
                  await getProductUseCase.call(
                    accessToken: AppConstants.accessToken!,
                    productAddressHeadersEntity: headers,
                    cancelToken: getProductCancelToken!,
                  );

                  await getProductRes.fold(
                        (Failure failure) async {
                          if(failure is DocumentNotFoundFailure)
                          {

                            deleteFakeLikeCancelToken?.cancel();
                            deleteFakeLikeCancelToken = CancelToken();

                            final Either<Failure,Unit> deleteFakeLikeResult = await deleteFakeLikeUseCase.call(accessToken: AppConstants.accessToken!, userId: Constants.user!.id!, addressHeaders: theLikedOffer, cancelToken: deleteFakeLikeCancelToken!);

                            return deleteFakeLikeResult.fold(
                                  (Failure failure){
                                anyFailure = failure;
                                return emit(state.copyWith(loadMoreButtonStatus: ErrorButton(failure.message)));
                              },
                                  (_){
                                fakeLikes.add(likedItemOperatingList.length + fake);
                                fake = fake + 1;
                                x = x+1;
                              },
                            );
                          }
                          else
                          {
                            anyFailure = failure;
                            return emit(state.copyWith(loadMoreButtonStatus: ErrorButton(failure.message)));
                          }
                        },
                        (ProductEntity product) async {
                      final ProductEntity updatedProduct = product.copyWith(
                        productSpecifies: op.productSpecifies,
                        productAdditions: op.productAdditions,
                      );
                      realOfferProducts.add(
                        OfferProductWithRealProductsValues(
                          offerProduct: updatedProduct,
                          offerProductOfferPieces: op.offerProductOfferPieces,
                        ),
                      );
                    },
                  );
                }

                if (anyFailure != null) return;

                likedItemOperatingList.add(
                  OfferWithRealProductsValues(
                    offerId: offer.offerId!,
                    offerProducts: realOfferProducts,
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
                  ),
                );

              }
          );

          if(Constants.appCubit.state.likes.length == likedItemOperatingList.length + fake || i == x-1)
          {
            if(Constants.appCubit.state.likes.length == likedItemOperatingList.length + fake)
            {
              show = false;
            }
            else
            {
              show = true;
            }
            i = x ;
          }

        }
        else
        {
          final ProductAddressHeadersEntity theLikedProduct = Constants.appCubit.state.likes[likedItemOperatingList.length + fake] as ProductAddressHeadersEntity;

          getProductCancelToken?.cancel();
          getProductCancelToken = CancelToken();

          final Either<Failure,ProductEntity> getProductResult = await getProductUseCase.call(accessToken: AppConstants.accessToken!, productAddressHeadersEntity: theLikedProduct, cancelToken: getProductCancelToken!);

          await getProductResult.fold(
                (Failure failure)async{
              if(failure is DocumentNotFoundFailure){

                deleteFakeLikeCancelToken?.cancel();
                deleteFakeLikeCancelToken = CancelToken();

                final Either<Failure,Unit> deleteFakeLikeResult = await deleteFakeLikeUseCase.call(accessToken: AppConstants.accessToken!, userId: Constants.user!.id!, addressHeaders: theLikedProduct, cancelToken: deleteFakeLikeCancelToken!);

                return deleteFakeLikeResult.fold(
                      (Failure failure){
                    anyFailure = failure;
                    return emit(state.copyWith(loadMoreButtonStatus: ErrorButton(failure.message)));
                  },
                      (_){
                    fakeLikes.add(likedItemOperatingList.length + fake);
                    fake = fake + 1;
                    x = x+1;
                  },
                );
              }
              else{
                anyFailure = failure;
                return emit(state.copyWith(loadMoreButtonStatus: ErrorButton(failure.message)));
              }
            },
                (ProductEntity product){
              likedItemOperatingList.add(ProductWithRealValues(productEntity: product));
            },
          );
          if(Constants.appCubit.state.likes.length == likedItemOperatingList.length + fake || i == x-1)
          {
            if(Constants.appCubit.state.likes.length == likedItemOperatingList.length + fake)
            {
              show = false;
            }
            else
            {
              show = true;
            }
            i = x ;
          }
        }
      }

      if(anyFailure != null) {
        return emit(state.copyWith(loadMoreButtonStatus: ErrorButton(anyFailure!.message)));
      }
      else{
        for (int fakeLike in fakeLikes)
        {
          Constants.appCubit.state.likes.removeAt(fakeLike);
        }

        Constants.appCubit.emit(Constants.appCubit.state.copyWith(likedItems: likedItemOperatingList),);

        Constants.appCubit.cleanFavoritesScreen();

        emit(
          state.copyWith(
              loadMoreButtonStatus: show! ? ShowButton() : HideButton()
          ),
        );
      }
    }
    else
    {
      emit(state.copyWith(loadMoreButtonStatus: HideButton()));
    }
  }
}