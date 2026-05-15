import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/delete_fake_like_use_case.dart';

import '../../../../core/failures/network_failures/network_failures.dart';
import '../../../../core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import '../../../../core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'favorite_states.dart';

class FavoriteCubit extends Cubit<FavoriteStates> {
  final SharedRepositoryImplementationMethods sharedMethods;
  final DeleteFakeLikeUseCase deleteFakeLikeUseCase;
  FavoriteCubit({
    required this.sharedMethods,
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

  void _handleStartLoading({required bool isLoadMore}) {
    if (isLoadMore) {
      emit(state.copyWith(loadMoreButtonStatus: LoadingButton()));
    } else {
      emit(
        state.copyWith(
          loadingState: Loading(),
          loadMoreButtonStatus: HideButton(),
        ),
      );
    }
  }

  int _fetchCount({
    required List<AddressHeadersAbstractClass> list,
    int wantedCount = 10,
    required int? likedItemOperatingListLengthOrNull,
  }) {
    final int listLength = list.length;
    final int likedItemOperatingListLength =
        likedItemOperatingListLengthOrNull ?? 0;

    final bool ifListIsBiggerThanWantedCount =
        (listLength - likedItemOperatingListLength >= wantedCount);

    final int theRestOfTheListLength =
        (listLength - likedItemOperatingListLength);

    return ifListIsBiggerThanWantedCount ? wantedCount : theRestOfTheListLength;
  }

  Future<void> getLikedItems() => _fetchLikedItems(isLoadMore: false);

  Future<void> loadMoreItems() => _fetchLikedItems(isLoadMore: true);

  Future<void> _fetchLikedItems({required bool isLoadMore}) async {
    if (!isLoadMore && AppConstants.user == null) {
      return emit(
        state.copyWith(
          loadingState: SuccessfulLoading(),
          loadMoreButtonStatus: HideButton(),
        ),
      );
    }

    _handleStartLoading(isLoadMore: isLoadMore);

    bool? show;
    Failure? anyFailure;
    final List<AddressHeadersAbstractClass> likes =
        AppConstants.appCubit.state.likes;

    List<RealValuesAbstractClass> operatingList = isLoadMore
        ? List<RealValuesAbstractClass>.from(
            AppConstants.appCubit.state.likedItems,
          )
        : [];

    if (likes.isNotEmpty) {
      int x = _fetchCount(
        list: likes,
        likedItemOperatingListLengthOrNull: isLoadMore
            ? operatingList.length
            : null,
      );

      if (isLoadMore && x == 0) {
        return emit(state.copyWith(loadMoreButtonStatus: HideButton()));
      }

      List<int> fakeLikes = [];
      for (int i = 0; i < x; i++) {
        final int currentIndex = operatingList.length + fake;
        if (currentIndex >= likes.length) break;

        final likedItem = likes[currentIndex];

        if (likedItem is OfferAddressHeadersEntity) {
          getOfferCancelToken?.cancel();
          getOfferCancelToken = CancelToken();
          final result = await sharedMethods.fetchOffer(
            partition: likedItem.offerPartition,
            brand: likedItem.offerBrand,
            offerId: likedItem.offerId,
            cancelToken: getOfferCancelToken!,
          );

          await result.fold(
            (failure) async => await _onFetchFailure(
              isLoadMore: isLoadMore,
              failure: failure,
              item: likedItem,
              currentIndex: currentIndex,
              onFakeLike: () {
                fakeLikes.add(currentIndex);
                fake++;
                x++;
              },
              onAnyFailure: (f) => anyFailure = f,
            ),
            (offer) async => operatingList.add(offer),
          );
        } else {
          final productItem = likedItem as ProductAddressHeadersEntity;
          getProductCancelToken?.cancel();
          getProductCancelToken = CancelToken();

          print(productItem.productPartition);
          print(productItem.productBrand);
          print(productItem.productCategory);
          print(productItem.productId);

          final result = await sharedMethods.fetchProduct(
            partition: productItem.productPartition,
            brand: productItem.productBrand,
            category: productItem.productCategory,
            productId: productItem.productId,
            cancelToken: getProductCancelToken!,
          );

          await result.fold(
            (failure) async => await _onFetchFailure(
              isLoadMore: isLoadMore,
              failure: failure,
              item: productItem,
              currentIndex: currentIndex,
              onFakeLike: () {
                fakeLikes.add(currentIndex);
                fake++;
                x++;
              },
              onAnyFailure: (f) => anyFailure = f,
            ),
            (product) async => operatingList.add(
              ProductWithRealValues(productEntity: product),
            ),
          );
        }

        if (anyFailure != null) break;

        if (likes.length == operatingList.length + fake || i == x - 1) {
          show = likes.length != operatingList.length + fake;
          i = x;
        }
      }

      if (anyFailure != null) return;

      for (int fakeLike in fakeLikes) {
        AppConstants.appCubit.state.likes.removeAt(fakeLike);
      }

      AppConstants.appCubit.emit(
        AppConstants.appCubit.state.copyWith(likedItems: operatingList),
      );

      if (isLoadMore) AppConstants.appCubit.cleanFavoritesScreen();

      emit(
        state.copyWith(
          loadingState: SuccessfulLoading(),
          loadMoreButtonStatus: (show ?? false) ? ShowButton(
            nextPageToken: ''
          ) : HideButton(),
        ),
      );
    } else {
      emit(
        state.copyWith(
          loadingState: SuccessfulLoading(),
          loadMoreButtonStatus: HideButton(),
        ),
      );
    }
  }

  Future<void> _onFetchFailure({
    required bool isLoadMore,
    required Failure failure,
    required dynamic item,
    required int currentIndex,
    required void Function() onFakeLike,
    required void Function(Failure) onAnyFailure,
  }) async {
    if (failure is NotFoundFailure || failure is InvalidArgumentFailure) {
      deleteFakeLikeCancelToken?.cancel();
      deleteFakeLikeCancelToken = CancelToken();

      final deleteResult = await deleteFakeLikeUseCase.call(
        userId: AppConstants.user!.id!,
        addressHeaders: item,
        cancelToken: deleteFakeLikeCancelToken!,
      );

      return deleteResult.fold((f) {
        onAnyFailure(f);
        _emitError(isLoadMore, f.message);
      }, (_) => onFakeLike());
    } else {
      onAnyFailure(failure);
      _emitError(isLoadMore, failure.message);
    }
  }

  void _emitError(bool isLoadMore, String message) {
    if (isLoadMore) {
      emit(state.copyWith(loadMoreButtonStatus: ErrorButton(message,'')));
    } else {
      emit(state.copyWith(loadingState: FailureLoading(message)));
    }
  }
}
