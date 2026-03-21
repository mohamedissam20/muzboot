import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_product_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/core/app_cubit/presentation/select_item/presentation/offer/bottom_sheet/offer_bottom_sheet.dart';
import 'package:shopping/shared/failures/document_already_exists_failure.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/real_values_abstract_class.dart';
import 'package:shopping/user/core/app_cubit/presentation/select_item/presentation/product/bottom_sheet/product_bottom_sheet.dart';
import '../../../../../shared/app_constants.dart';
import '../../../constants.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../routes.dart';
import 'app_states.dart';

class AppCubit extends Cubit<AppStates>
    with OfferBottomSheetMixin, ProductBottomSheetMixin {
  final LikeUseCase likeUseCase;
  final UnlikeUseCase unlikeUseCase;

  final bool initialIsDarkTheme;
  final bool initialIsPhoneWidth;

  AppCubit({
    required this.likeUseCase,
    required this.unlikeUseCase,
    required this.initialIsDarkTheme,
    required this.initialIsPhoneWidth,
  }) : super(
         AppStates.initial(
           isDarkTheme: initialIsDarkTheme,
           isPhoneWidth: initialIsPhoneWidth,
         ),
       );

  @override
  void emit(AppStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  CancelToken? likeCancelToken;
  CancelToken? unlikeCancelToken;

  void darken() async {
    final Either<Failure, Unit> darkenResult = await Constants.cacheHelper
        .saveData(key: 'dark', value: true);

    return darkenResult.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        return emit(state.copyWith(isDarkTheme: false));
      },
      (_) {
        return emit(state.copyWith(isDarkTheme: true));
      },
    );
  }

  void lighten() async {
    final Either<Failure, Unit> lightenResult = await Constants.cacheHelper
        .saveData(key: 'dark', value: false);

    return lightenResult.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        return emit(state.copyWith(isDarkTheme: true));
      },
      (_) {
        return emit(state.copyWith(isDarkTheme: false));
      },
    );
  }

  Future<void> like({required RealValuesAbstractClass item}) async {
    likeCancelToken = CancelToken();

    if (item is ProductWithRealValues) {
      emit(
        state.copyWith(
          likes: List<AddressHeadersAbstractClass>.from(state.likes)
            ..add(
              ProductAddressHeadersEntity(
                productPartition: item.productEntity.productPartition,
                productBrand: item.productEntity.productBrand,
                productCategory: item.productEntity.productCategory,
                productId: item.productEntity.productId!,
              ),
            ),
          likedItems: List<RealValuesAbstractClass>.from(state.likedItems)
            ..add(item),
        ),
      );
    } else if (item is OfferWithRealProductsValues) {
      emit(
        state.copyWith(
          likes: List<AddressHeadersAbstractClass>.from(state.likes)
            ..add(
              OfferAddressHeadersEntity(
                offerPartition: item.offerPartition,
                offerBrand: item.offerBrand,
                offerId: item.offerId,
              ),
            ),
          likedItems: List<RealValuesAbstractClass>.from(state.likedItems)
            ..add(item),
        ),
      );
    }

    final Either<Failure, Unit> likeResult = await likeUseCase.call(
      accessToken: AppConstants.accessToken!,
      userId: Constants.user!.id!,
      item: item is OfferWithRealProductsValues
          ? OfferEntity(
              offerId: item.offerId,
              offerProducts: item.offerProducts
                  .map(
                    (offerProduct) => OfferProductEntity(
                      productAddressHeadersEntity: ProductAddressHeadersEntity(
                        productPartition:
                            offerProduct.offerProduct.productPartition,
                        productBrand: offerProduct.offerProduct.productBrand,
                        productCategory:
                            offerProduct.offerProduct.productCategory,
                        productId: offerProduct.offerProduct.productId!,
                      ),
                      offerProductOfferPieces:
                          offerProduct.offerProductOfferPieces,
                      productSpecifies:
                          offerProduct.offerProduct.productSpecifies,
                      productAdditions:
                          offerProduct.offerProduct.productAdditions,
                    ),
                  )
                  .toList(),
              offerName: item.offerName,
              offerDescription: item.offerDescription,
              offerNewPrice: item.offerNewPrice,
              offerExpirationDate: item.offerExpirationDate,
              offerMaxPieces: item.offerMaxPieces,
              offerPartition: item.offerPartition,
              offerBrand: item.offerBrand,
              offerFullStars: item.offerFullStars,
              offerHalfStars: item.offerHalfStars,
              offerEmptyStars: item.offerEmptyStars,
            )
          : item is ProductWithRealValues
          ? ProductEntity(
              productId: item.productEntity.productId,
              productFullStars: item.productEntity.productFullStars,
              productHalfStars: item.productEntity.productHalfStars,
              productEmptyStars: item.productEntity.productEmptyStars,
              productDescription: item.productEntity.productDescription,
              productImages: item.productEntity.productImages,
              productName: item.productEntity.productName,
              productPrice: item.productEntity.productPrice,
              productPartition: item.productEntity.productPartition,
              productBrand: item.productEntity.productBrand,
              productCategory: item.productEntity.productCategory,
              productSpecifies: item.productEntity.productSpecifies,
              productAdditions: item.productEntity.productAdditions,
              productMaxPieces: item.productEntity.productMaxPieces,
            )
          : throw Exception(),
      cancelToken: likeCancelToken!,
    );

    return likeResult.fold((Failure failure) {
      if (failure is! DocumentAlreadyExistsFailure) {
        if (item is ProductWithRealValues) {
          emit(
            state.copyWith(
              likes: List<AddressHeadersAbstractClass>.from(state.likes)
                ..removeWhere(
                  (element) =>
                      (element is ProductAddressHeadersEntity &&
                          element.productId == item.productEntity.productId) ||
                      (element is OfferAddressHeadersEntity &&
                          element.offerId == item.productEntity.productId),
                ),
              likedItems: List<RealValuesAbstractClass>.from(state.likedItems)
                ..removeWhere(
                  (element) =>
                      (element is ProductWithRealValues &&
                          element.productEntity.productId ==
                              item.productEntity.productId) ||
                      (element is OfferWithRealProductsValues &&
                          element.offerId == item.productEntity.productId),
                ),
            ),
          );
        } else if (item is OfferWithRealProductsValues) {
          emit(
            state.copyWith(
              likes: List<AddressHeadersAbstractClass>.from(state.likes)
                ..removeWhere(
                  (element) =>
                      (element is ProductAddressHeadersEntity &&
                          element.productId == item.offerId) ||
                      (element is OfferAddressHeadersEntity &&
                          element.offerId == item.offerId),
                ),
              likedItems: List<RealValuesAbstractClass>.from(state.likedItems)
                ..removeWhere(
                  (element) =>
                      (element is ProductWithRealValues &&
                          element.productEntity.productId == item.offerId) ||
                      (element is OfferWithRealProductsValues &&
                          element.offerId == item.offerId),
                ),
            ),
          );
        }
        return showToast(text: failure.message, state: ToastStates.error);
      }
    }, (_) => unit);
  }

  Future<void> unlike({required RealValuesAbstractClass item}) async {
    unlikeCancelToken = CancelToken();

    if (item is ProductWithRealValues) {
      emit(
        state.copyWith(
          likes: List<AddressHeadersAbstractClass>.from(state.likes)
            ..removeWhere(
              (element) =>
                  (element is ProductAddressHeadersEntity &&
                      element.productId == item.productEntity.productId) ||
                  (element is OfferAddressHeadersEntity &&
                      element.offerId == item.productEntity.productId),
            ),
          likedItems: List<RealValuesAbstractClass>.from(state.likedItems)
            ..removeWhere(
              (element) =>
                  (element is ProductWithRealValues &&
                      element.productEntity.productId ==
                          item.productEntity.productId) ||
                  (element is OfferWithRealProductsValues &&
                      element.offerId == item.productEntity.productId),
            ),
        ),
      );
    } else if (item is OfferWithRealProductsValues) {
      emit(
        state.copyWith(
          likes: List<AddressHeadersAbstractClass>.from(state.likes)
            ..removeWhere(
              (element) =>
                  (element is ProductAddressHeadersEntity &&
                      element.productId == item.offerId) ||
                  (element is OfferAddressHeadersEntity &&
                      element.offerId == item.offerId),
            ),
          likedItems: List<RealValuesAbstractClass>.from(state.likedItems)
            ..removeWhere(
              (element) =>
                  (element is ProductWithRealValues &&
                      element.productEntity.productId == item.offerId) ||
                  (element is OfferWithRealProductsValues &&
                      element.offerId == item.offerId),
            ),
        ),
      );
    }

    final Either<Failure, Unit> unlikeResult = await unlikeUseCase.call(
      accessToken: AppConstants.accessToken!,
      userId: Constants.user!.id!,
      item: item is OfferWithRealProductsValues
          ? OfferEntity(
              offerId: item.offerId,
              offerProducts: item.offerProducts
                  .map(
                    (offerProduct) => OfferProductEntity(
                      productAddressHeadersEntity: ProductAddressHeadersEntity(
                        productPartition:
                            offerProduct.offerProduct.productPartition,
                        productBrand: offerProduct.offerProduct.productBrand,
                        productCategory:
                            offerProduct.offerProduct.productCategory,
                        productId: offerProduct.offerProduct.productId!,
                      ),
                      offerProductOfferPieces:
                          offerProduct.offerProductOfferPieces,
                      productSpecifies:
                          offerProduct.offerProduct.productSpecifies,
                      productAdditions:
                          offerProduct.offerProduct.productAdditions,
                    ),
                  )
                  .toList(),
              offerName: item.offerName,
              offerDescription: item.offerDescription,
              offerNewPrice: item.offerNewPrice,
              offerExpirationDate: item.offerExpirationDate,
              offerMaxPieces: item.offerMaxPieces,
              offerPartition: item.offerPartition,
              offerBrand: item.offerBrand,
              offerFullStars: item.offerFullStars,
              offerHalfStars: item.offerHalfStars,
              offerEmptyStars: item.offerEmptyStars,
            )
          : item is ProductWithRealValues
          ? ProductEntity(
              productId: item.productEntity.productId,
              productFullStars: item.productEntity.productFullStars,
              productHalfStars: item.productEntity.productHalfStars,
              productEmptyStars: item.productEntity.productEmptyStars,
              productDescription: item.productEntity.productDescription,
              productImages: item.productEntity.productImages,
              productName: item.productEntity.productName,
              productPrice: item.productEntity.productPrice,
              productPartition: item.productEntity.productPartition,
              productBrand: item.productEntity.productBrand,
              productCategory: item.productEntity.productCategory,
              productSpecifies: item.productEntity.productSpecifies,
              productAdditions: item.productEntity.productAdditions,
              productMaxPieces: item.productEntity.productMaxPieces,
            )
          : throw Exception(),
      cancelToken: unlikeCancelToken!,
    );

    return unlikeResult.fold((Failure failure) {
      if (item is ProductWithRealValues) {
        emit(
          state.copyWith(
            likes: List<AddressHeadersAbstractClass>.from(state.likes)
              ..add(
                ProductAddressHeadersEntity(
                  productPartition: item.productEntity.productPartition,
                  productBrand: item.productEntity.productBrand,
                  productCategory: item.productEntity.productCategory,
                  productId: item.productEntity.productId!,
                ),
              ),
            likedItems: List<RealValuesAbstractClass>.from(state.likedItems)
              ..add(item),
          ),
        );
      } else if (item is OfferWithRealProductsValues) {
        emit(
          state.copyWith(
            likes: List<AddressHeadersAbstractClass>.from(state.likes)
              ..add(
                OfferAddressHeadersEntity(
                  offerPartition: item.offerPartition,
                  offerBrand: item.offerBrand,
                  offerId: item.offerId,
                ),
              ),
            likedItems: List<RealValuesAbstractClass>.from(state.likedItems)
              ..add(item),
          ),
        );
      }
      return showToast(text: failure.message, state: ToastStates.error);
    }, (_) => unit);
  }

  bool likesContainProduct({required ProductWithRealValues product}) {
    bool isLiked = false;
    state.likes.map((like) {
      if (like is ProductAddressHeadersEntity) {
        if (like.productId == product.productEntity.productId) {
          isLiked = true;
        }
      }
    });
    return isLiked;
  }

  bool likesContainOffer({required OfferWithRealProductsValues offer}) {
    bool isLiked = false;
    state.likes.map((like) {
      if (like is OfferAddressHeadersEntity) {
        if (like.offerId == offer.offerId) {
          isLiked = true;
        }
      }
    });
    return isLiked;
  }

  void cleanFavoritesScreen() {
    final List<int> removedIndexes = [];
    for (int i = 0; i < state.likedItems.length; i++) {
      final RealValuesAbstractClass item = state.likedItems[i];
      if (item is ProductWithRealValues) {
        if (!likesContainProduct(product: item)) {
          removedIndexes.add(i);
        }
      } else if (item is OfferWithRealProductsValues) {
        if (!likesContainOffer(offer: item)) {
          removedIndexes.add(i);
        }
      }
    }
    final List<RealValuesAbstractClass> likedItems =
        List<RealValuesAbstractClass>.from(state.likedItems);
    removedIndexes.map((index) {
      likedItems.removeAt(index);
    });
    emit(state.copyWith(likedItems: likedItems));
  }

  Future<void> logout() async {
    Constants.user = null;
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    emit(state.copyWith(likes: [], likedItems: []));

    await Constants.cacheHelper.removeData(
      key: Constants.cacheHelper.isLoggedIn,
    );

    final remindMeKey = Constants.cacheHelper.getData(
      key: Constants.cacheHelper.remindMe,
    );

    if (remindMeKey.isLeft()) {
      await Constants.secureStorageHelper.removeData(
        key: Constants.secureStorageHelper.refreshTokenEndPoint,
      );
      Routes.resetTo(Routes.registerScreen);
    } else {
      final data = remindMeKey.getOrElse(() => throw Exception());
      if (data != null) {
        Routes.resetTo(Routes.remindMeScreen);
      } else {
        await Constants.secureStorageHelper.removeData(
          key: Constants.secureStorageHelper.refreshTokenEndPoint,
        );
        Routes.resetTo(Routes.registerScreen);
      }
    }
  }
}
