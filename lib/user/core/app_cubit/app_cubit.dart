import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/offer_bottom_sheet.dart';
import 'package:shopping/shared/failures/document_already_exists_failure.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/product_bottom_sheet.dart';
import '../../../shared/app_constants.dart';
import '../utils/constants.dart';
import '../features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import '../features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import '../features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import '../router/routes.dart';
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
      item: item,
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
      item: item,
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
