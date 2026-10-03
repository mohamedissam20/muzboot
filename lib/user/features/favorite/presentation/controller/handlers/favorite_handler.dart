import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/delete_fake_like_use_case.dart';

import '../../../../../core/failures/network_failures/network_failures.dart';
import '../favorite_cubit.dart';

class FavoriteHandler {
  final FavoriteCubit _cubit;
  final SharedRepositoryImplementationMethods sharedMethods;
  final DeleteFakeLikeUseCase deleteFakeLikeUseCase;

  CancelToken? getProductCancelToken;
  CancelToken? deleteFakeLikeCancelToken;

  FavoriteHandler(
    this._cubit, {
    required this.sharedMethods,
    required this.deleteFakeLikeUseCase,
  });

  void _handleStartLoading({required bool isLoadMore}) {
    if (_cubit.isClosed) return;

    if (isLoadMore) {
      _cubit.emit(_cubit.state.copyWith(loadMoreButtonStatus: LoadingButton()));
    } else {
      _cubit.emit(
        _cubit.state.copyWith(
          loadingState: Loading(),
          loadMoreButtonStatus: HideButton(),
        ),
      );
    }
  }

  int _fetchCount({
    required List<ProductAddressHeadersEntity> list,
    int wantedCount = 10,
    required int? likedItemOperatingListLengthOrNull,
  }) {
    final int listLength = list.length;
    final int likedItemOperatingListLength =
        likedItemOperatingListLengthOrNull ?? 0;

    final bool ifListIsBiggerThanWantedCount =
        (listLength - likedItemOperatingListLength >= wantedCount);

    final int theRestOfTheListLength = (listLength - likedItemOperatingListLength);

    return ifListIsBiggerThanWantedCount ? wantedCount : theRestOfTheListLength;
  }

  Future<void> getLikedItems() => _fetchLikedItems(isLoadMore: false);

  Future<void> loadMoreItems() => _fetchLikedItems(isLoadMore: true);

  Future<void> _fetchLikedItems({required bool isLoadMore}) async {
    if (_cubit.isClosed) return;

    if (!isLoadMore && AppConstants.user == null) {
      _cubit.emit(
        _cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          loadMoreButtonStatus: HideButton(),
        ),
      );
      return;
    }

    _handleStartLoading(isLoadMore: isLoadMore);

    bool? show;
    Failure? anyFailure;
    final List<ProductAddressHeadersEntity> likes = AppConstants.appCubit.state.likes;

    List<ProductEntity> operatingList = isLoadMore
        ? List<ProductEntity>.from(AppConstants.appCubit.state.likedItems)
        : [];

    if (likes.isNotEmpty) {
      int x = _fetchCount(
        list: likes,
        likedItemOperatingListLengthOrNull: isLoadMore ? operatingList.length : null,
      );

      if (isLoadMore && x == 0) {
        _cubit.emit(_cubit.state.copyWith(loadMoreButtonStatus: HideButton()));
        return;
      }

      List<int> fakeLikes = [];
      for (int i = 0; i < x; i++) {
        final int currentIndex = operatingList.length + _cubit.fake;
        if (currentIndex >= likes.length) break;

        final likedItem = likes[currentIndex];

        final productItem = likedItem;
        getProductCancelToken?.cancel();
        getProductCancelToken = CancelToken();

        final result = await sharedMethods.fetchProduct(
          partition: productItem.productPartition,
          brand: productItem.productBrand,
          category: productItem.productCategory,
          productId: productItem.productId,
          cancelToken: getProductCancelToken!,
        );

        if (_cubit.isClosed) return;

        await result.fold(
          (failure) async => await _onFetchFailure(
            isLoadMore: isLoadMore,
            failure: failure,
            item: productItem,
            currentIndex: currentIndex,
            onFakeLike: () {
              fakeLikes.add(currentIndex);
              _cubit.fake++;
              x++;
            },
            onAnyFailure: (f) => anyFailure = f,
          ),
          (product) async => operatingList.add(product),
        );

        if (anyFailure != null) break;

        if (likes.length == operatingList.length + _cubit.fake || i == x - 1) {
          show = likes.length != operatingList.length + _cubit.fake;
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

      _cubit.emit(
        _cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          loadMoreButtonStatus: (show ?? false)
              ? ShowButton(nextPageToken: '')
              : HideButton(),
        ),
      );
    } else {
      _cubit.emit(
        _cubit.state.copyWith(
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
    if (_cubit.isClosed) return;

    if (failure is NotFoundFailure || failure is InvalidArgumentFailure) {
      deleteFakeLikeCancelToken?.cancel();
      deleteFakeLikeCancelToken = CancelToken();

      final deleteResult = await deleteFakeLikeUseCase.call(
        userId: AppConstants.user!.id!,
        addressHeaders: item,
        cancelToken: deleteFakeLikeCancelToken!,
      );

      if (_cubit.isClosed) return;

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
    if (_cubit.isClosed) return;

    if (isLoadMore) {
      _cubit.emit(_cubit.state.copyWith(loadMoreButtonStatus: ErrorButton(message, '')));
    } else {
      _cubit.emit(_cubit.state.copyWith(loadingState: FailureLoading(message)));
    }
  }

  void dispose() {
    getProductCancelToken?.cancel();
    deleteFakeLikeCancelToken?.cancel();
  }
}
