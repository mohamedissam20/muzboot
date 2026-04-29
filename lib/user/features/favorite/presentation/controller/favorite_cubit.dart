import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/dio_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/delete_fake_like_use_case.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/get_offer_use_case.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/get_product_use_case.dart';

import '../../../../core/failures/failure_abstract_class.dart';
import '../../../../core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import '../../../../core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'favorite_states.dart';

class FavoriteCubit extends Cubit<FavoriteStates> {
  final GetProductUseCase getProductUseCase;
  final GetOfferUseCase getOfferUseCase;
  final DeleteFakeLikeUseCase deleteFakeLikeUseCase;
  FavoriteCubit({
    required this.getProductUseCase,
    required this.getOfferUseCase,
    required this.deleteFakeLikeUseCase,
  }) : super(FavoriteStates.initial());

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
    if (AppConstants.user == null) {
      return emit(
        state.copyWith(
          loadingState: SuccessfulLoading(),
          loadMoreButtonStatus: HideButton(),
        ),
      );
    }

    emit(
      state.copyWith(
        loadingState: Loading(),
        loadMoreButtonStatus: HideButton(),
      ),
    );

    bool? show;

    Failure? anyFailure;
    if (AppConstants.appCubit.state.likes.isNotEmpty) {
      int x = AppConstants.appCubit.state.likes.length >= 10
          ? 10
          : AppConstants.appCubit.state.likes.length;
      List<int> fakeLikes = [];
      List<RealValuesAbstractClass> productsAndOffersTemp = [];
      for (int i = 0; i < x; i++) {
        if (AppConstants.appCubit.state.likes[productsAndOffersTemp.length +
                fake]
            is OfferAddressHeadersEntity) {
          final OfferAddressHeadersEntity theLikedOffer =
              AppConstants.appCubit.state.likes[productsAndOffersTemp.length +
                      fake]
                  as OfferAddressHeadersEntity;
          getOfferCancelToken?.cancel();
          getOfferCancelToken = CancelToken();
          final Either<AppError, OfferWithRealProductsValues> getOfferResult =
              await getOfferUseCase.call(
                offerAddressHeadersEntity: theLikedOffer,
                cancelToken: getOfferCancelToken!,
              );

          await getOfferResult.fold(
            (AppError failure) async {
              if (failure is DocumentNotFoundFailure) {
                deleteFakeLikeCancelToken?.cancel();
                deleteFakeLikeCancelToken = CancelToken();

                final Either<AppError, Unit> deleteFakeLikeResult =
                    await deleteFakeLikeUseCase.call(
                      userId: AppConstants.user!.id!,
                      addressHeaders: theLikedOffer,
                      cancelToken: deleteFakeLikeCancelToken!,
                    );

                return deleteFakeLikeResult.fold(
                  (AppError failure) {
                    anyFailure = failure;
                    return emit(
                      state.copyWith(
                        loadingState: FailureLoading(failure.message),
                      ),
                    );
                  },
                  (_) {
                    fakeLikes.add(productsAndOffersTemp.length + fake);
                    fake = fake + 1;
                    x = x + 1;
                  },
                );
              } else {
                anyFailure = failure;
                return emit(
                  state.copyWith(loadingState: FailureLoading(failure.message)),
                );
              }
            },

            (OfferWithRealProductsValues offer) async {
              productsAndOffersTemp.add(offer);
            },
          );

          if (AppConstants.appCubit.state.likes.length ==
                  productsAndOffersTemp.length + fake ||
              i == x - 1) {
            if (AppConstants.appCubit.state.likes.length ==
                productsAndOffersTemp.length + fake) {
              show = false;
            } else {
              show = true;
            }
            i = x;
          }
        } else {
          final ProductAddressHeadersEntity theLikedProduct =
              AppConstants.appCubit.state.likes[productsAndOffersTemp.length +
                      fake]
                  as ProductAddressHeadersEntity;

          getProductCancelToken?.cancel();
          getProductCancelToken = CancelToken();

          final Either<AppError, ProductWithRealValues> getProductResult =
              await getProductUseCase.call(
                productAddressHeadersEntity: theLikedProduct,
                cancelToken: getProductCancelToken!,
              );

          await getProductResult.fold(
            (AppError failure) async {
              if (failure is DocumentNotFoundFailure) {
                deleteFakeLikeCancelToken?.cancel();
                deleteFakeLikeCancelToken = CancelToken();

                final Either<AppError, Unit> deleteFakeLikeResult =
                    await deleteFakeLikeUseCase.call(
                      userId: AppConstants.user!.id!,
                      addressHeaders: theLikedProduct,
                      cancelToken: deleteFakeLikeCancelToken!,
                    );

                return deleteFakeLikeResult.fold(
                  (AppError failure) {
                    anyFailure = failure;
                    return emit(
                      state.copyWith(
                        loadingState: FailureLoading(failure.message),
                      ),
                    );
                  },
                  (_) {
                    fakeLikes.add(productsAndOffersTemp.length + fake);
                    fake = fake + 1;
                    x = x + 1;
                  },
                );
              } else {
                anyFailure = failure;
                return emit(
                  state.copyWith(loadingState: FailureLoading(failure.message)),
                );
              }
            },
            (ProductWithRealValues product) {
              productsAndOffersTemp.add(product);
            },
          );
          if (AppConstants.appCubit.state.likes.length ==
                  productsAndOffersTemp.length + fake ||
              i == x - 1) {
            if (AppConstants.appCubit.state.likes.length ==
                productsAndOffersTemp.length + fake) {
              show = false;
            } else {
              show = true;
            }
            i = x;
          }
        }
      }

      if (anyFailure != null) {
        return emit(
          state.copyWith(loadingState: FailureLoading(anyFailure!.message)),
        );
      } else {
        for (int fakeLike in fakeLikes) {
          AppConstants.appCubit.state.likes.removeAt(fakeLike);
        }

        AppConstants.appCubit.emit(
          AppConstants.appCubit.state.copyWith(
            likedItems: productsAndOffersTemp,
          ),
        );

        emit(
          state.copyWith(
            loadingState: SuccessfulLoading(),
            loadMoreButtonStatus: show! ? ShowButton() : HideButton(),
          ),
        );
      }
    } else {
      emit(
        state.copyWith(
          loadingState: SuccessfulLoading(),
          loadMoreButtonStatus: HideButton(),
        ),
      );
    }
  }

  Future<void> loadMoreItems() async {
    emit(state.copyWith(loadMoreButtonStatus: LoadingButton()));
    bool? show;

    Failure? anyFailure;
    List<RealValuesAbstractClass> likedItemOperatingList =
        List<RealValuesAbstractClass>.from(
          AppConstants.appCubit.state.likedItems,
        );

    if (AppConstants.appCubit.state.likes.isNotEmpty) {
      int x =
          (AppConstants.appCubit.state.likes.length -
                  likedItemOperatingList.length >=
              10)
          ? 10
          : (AppConstants.appCubit.state.likes.length -
                likedItemOperatingList.length);
      if (x == 0 && AppConstants.appCubit.state.likes.isNotEmpty) {
        return emit(state.copyWith(loadMoreButtonStatus: HideButton()));
      }
      List<int> fakeLikes = [];
      for (int i = 0; i < x; i++) {
        if (AppConstants.appCubit.state.likes[likedItemOperatingList.length +
                fake]
            is OfferAddressHeadersEntity) {
          final OfferAddressHeadersEntity theLikedOffer =
              AppConstants.appCubit.state.likes[likedItemOperatingList.length +
                      fake]
                  as OfferAddressHeadersEntity;
          getOfferCancelToken?.cancel();
          getOfferCancelToken = CancelToken();
          final Either<AppError, OfferWithRealProductsValues> getOfferResult =
              await getOfferUseCase.call(
                offerAddressHeadersEntity: theLikedOffer,
                cancelToken: getOfferCancelToken!,
              );

          await getOfferResult.fold(
            (AppError failure) async {
              if (failure is DocumentNotFoundFailure) {
                deleteFakeLikeCancelToken?.cancel();
                deleteFakeLikeCancelToken = CancelToken();

                final Either<AppError, Unit> deleteFakeLikeResult =
                    await deleteFakeLikeUseCase.call(
                      userId: AppConstants.user!.id!,
                      addressHeaders: theLikedOffer,
                      cancelToken: deleteFakeLikeCancelToken!,
                    );

                return deleteFakeLikeResult.fold(
                  (AppError failure) {
                    anyFailure = failure;
                    return emit(
                      state.copyWith(
                        loadMoreButtonStatus: ErrorButton(failure.message),
                      ),
                    );
                  },
                  (_) {
                    fakeLikes.add(likedItemOperatingList.length + fake);
                    fake = fake + 1;
                    x = x + 1;
                  },
                );
              } else {
                anyFailure = failure;
                return emit(
                  state.copyWith(
                    loadMoreButtonStatus: ErrorButton(failure.message),
                  ),
                );
              }
            },
            (OfferWithRealProductsValues offer) async {
              likedItemOperatingList.add(offer);
            },
          );

          if (AppConstants.appCubit.state.likes.length ==
                  likedItemOperatingList.length + fake ||
              i == x - 1) {
            if (AppConstants.appCubit.state.likes.length ==
                likedItemOperatingList.length + fake) {
              show = false;
            } else {
              show = true;
            }
            i = x;
          }
        } else {
          final ProductAddressHeadersEntity theLikedProduct =
              AppConstants.appCubit.state.likes[likedItemOperatingList.length +
                      fake]
                  as ProductAddressHeadersEntity;

          getProductCancelToken?.cancel();
          getProductCancelToken = CancelToken();

          final Either<AppError, ProductWithRealValues> getProductResult =
              await getProductUseCase.call(
                productAddressHeadersEntity: theLikedProduct,
                cancelToken: getProductCancelToken!,
              );

          await getProductResult.fold(
            (AppError failure) async {
              if (failure is DocumentNotFoundFailure) {
                deleteFakeLikeCancelToken?.cancel();
                deleteFakeLikeCancelToken = CancelToken();

                final Either<AppError, Unit> deleteFakeLikeResult =
                    await deleteFakeLikeUseCase.call(
                      userId: AppConstants.user!.id!,
                      addressHeaders: theLikedProduct,
                      cancelToken: deleteFakeLikeCancelToken!,
                    );

                return deleteFakeLikeResult.fold(
                  (AppError failure) {
                    anyFailure = failure;
                    return emit(
                      state.copyWith(
                        loadMoreButtonStatus: ErrorButton(failure.message),
                      ),
                    );
                  },
                  (_) {
                    fakeLikes.add(likedItemOperatingList.length + fake);
                    fake = fake + 1;
                    x = x + 1;
                  },
                );
              } else {
                anyFailure = failure;
                return emit(
                  state.copyWith(
                    loadMoreButtonStatus: ErrorButton(failure.message),
                  ),
                );
              }
            },
            (ProductWithRealValues product) {
              likedItemOperatingList.add(product);
            },
          );
          if (AppConstants.appCubit.state.likes.length ==
                  likedItemOperatingList.length + fake ||
              i == x - 1) {
            if (AppConstants.appCubit.state.likes.length ==
                likedItemOperatingList.length + fake) {
              show = false;
            } else {
              show = true;
            }
            i = x;
          }
        }
      }

      if (anyFailure != null) {
        return emit(
          state.copyWith(
            loadMoreButtonStatus: ErrorButton(anyFailure!.message),
          ),
        );
      } else {
        for (int fakeLike in fakeLikes) {
          AppConstants.appCubit.state.likes.removeAt(fakeLike);
        }

        AppConstants.appCubit.emit(
          AppConstants.appCubit.state.copyWith(
            likedItems: likedItemOperatingList,
          ),
        );

        AppConstants.appCubit.cleanFavoritesScreen();

        emit(
          state.copyWith(
            loadMoreButtonStatus: show! ? ShowButton() : HideButton(),
          ),
        );
      }
    } else {
      emit(state.copyWith(loadMoreButtonStatus: HideButton()));
    }
  }
}
