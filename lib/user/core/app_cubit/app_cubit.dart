import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import '../failures/failure.dart';
import '../features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import '../features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import '../features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import '../router/routes.dart';
import 'app_states.dart';

class AppCubit extends Cubit<AppStates> {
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
    final Either<Failure, Unit> darkenResult = await AppConstants.cacheHelper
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
    final Either<Failure, Unit> lightenResult = await AppConstants.cacheHelper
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
                productPartition:
                    item.productEntity.productPartition.partitionId,
                productBrand: item.productEntity.productBrand.brandId!,
                productCategory: item.productEntity.productCategory.categoryId,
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
                offerPartition: item.offerPartition.partitionId,
                offerBrand: item.offerBrand.brandId!,
                offerId: item.offerId,
              ),
            ),
          likedItems: List<RealValuesAbstractClass>.from(state.likedItems)
            ..add(item),
        ),
      );
    }

    final Either<Failure, Unit> likeResult = await likeUseCase.call(
      userId: AppConstants.user!.id!,
      item: item,
      cancelToken: likeCancelToken!,
    );

    return likeResult.fold((Failure failure) {
      if (failure is! ConflictFailure) {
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
      userId: AppConstants.user!.id!,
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
                  productPartition:
                      item.productEntity.productPartition.partitionId,
                  productBrand: item.productEntity.productBrand.brandId!,
                  productCategory:
                      item.productEntity.productCategory.categoryId,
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
                  offerPartition: item.offerPartition.partitionId,
                  offerBrand: item.offerBrand.brandId!,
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

  void setUserLocation({
    required String writtenLocation,
    required LatLng latLng,
  }) {
    AppConstants.user = AppConstants.user!.copyWith(
      writtenLocation: writtenLocation,
      lat: latLng.latitude,
      lng: latLng.longitude,
    );
    emit(state.copyWith(writtenLocation: writtenLocation));
  }

  void setNameAndImage({
    required String firstname,
    required String lastname,
    required String? image,
  }) => emit(
    state.copyWith(firstName: firstname, lastName: lastname, image: image),
  );

  Future<void> logout() async {
    AppConstants.user = null;
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    emit(state.copyWith(likes: [], likedItems: []));

    await AppConstants.cacheHelper.removeData(
      key: AppConstants.cacheHelper.isLoggedIn,
    );

    final remindMeKey = AppConstants.cacheHelper.getData(
      key: AppConstants.cacheHelper.remindMe,
    );

    if (remindMeKey.isLeft()) {
      await AppConstants.secureStorageHelper.removeData(
        key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
      );
      Routes.resetTo(Routes.registerScreen);
    } else {
      final data = remindMeKey.getOrElse(() => throw Exception());
      if (data != null) {
        Routes.resetTo(Routes.remindMeScreen);
      } else {
        await AppConstants.secureStorageHelper.removeData(
          key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
        );
        Routes.resetTo(Routes.registerScreen);
      }
    }
  }
}
