import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_category_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';

import '../brand_items_cubit.dart';

class BrandItemsHandler {
  final BrandItemsCubit _cubit;
  final GetCategoryUseCase getCategoryUseCase;
  final LoadMoreCategoryProductsUseCase loadMoreCategoryProductsUseCase;
  final GetCategoryProductsUseCase getCategoryProductsUseCase;

  BrandItemsHandler(
    this._cubit, {
    required this.getCategoryUseCase,
    required this.loadMoreCategoryProductsUseCase,
    required this.getCategoryProductsUseCase,
  });

  Future<void> getCategories({
    required String partitionId,
    required BrandEntity brandEntity,
  }) async {
    if (_cubit.isClosed) return;

    _cubit.categories = [];
    _cubit.emit(BrandItemsStates.initial());

    if (_cubit.getCategoryCancelToken != null) {
      if (!_cubit.getCategoryCancelToken!.isCancelled) {
        return;
      }
      _cubit.getCategoryCancelToken = CancelToken();
    } else {
      _cubit.getCategoryCancelToken = CancelToken();
    }

    final Either<Failure, List<CategoryEntity>> categoriesResult =
        await getCategoryUseCase.call(
          partitionId: partitionId,
          brandId: brandEntity.brandId!,
          cancelToken: _cubit.getCategoryCancelToken!,
        );

    if (_cubit.isClosed) return;

    _cubit.getCategoryCancelToken?.cancel();

    if (categoriesResult.isLeft()) {
      final Failure failure = categoriesResult.swap().getOrElse(
        () => throw Exception(),
      );
      _cubit.emit(
        _cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
      );
      return;
    }

    _cubit.categories = categoriesResult.getOrElse(() => throw Exception());

    _cubit.emit(
      _cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        selectedCategory: _cubit.categories.first.categoryId,
      ),
    );

    if (_cubit.isClosed) return;

    _cubit.getCategoryProducts(
      partitionId: partitionId,
      brandId: brandEntity.brandId!,
      categoryId: _cubit.categories.first.categoryId,
    );
  }

  Future<void> loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required String nextPageToken,
  }) async {
    if (_cubit.isClosed) return;

    if (_cubit.loadMoreCategoryProductsCancelToken.containsKey(categoryId)) {
      if (!_cubit.loadMoreCategoryProductsCancelToken[categoryId]!.isCancelled) {
        return;
      }
      _cubit.loadMoreCategoryProductsCancelToken[categoryId] = CancelToken();
    } else {
      _cubit.loadMoreCategoryProductsCancelToken[categoryId] = CancelToken();
    }

    _cubit.emit(
      _cubit.state.copyWith(
        categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
          _cubit.state.categoryLoadMoreButtonsStatus,
        )..update(
          categoryId,
          (LoadMoreButtonStatus oldValue) => LoadingButton(),
        ),
      ),
    );

    final loadMoreCategoryProductsResult = await loadMoreCategoryProductsUseCase
        .call(
          partitionId: partitionId,
          brandId: brandId,
          categoryId: categoryId,
          nextPageToken: nextPageToken,
          cancelToken: _cubit.loadMoreCategoryProductsCancelToken[categoryId]!,
        );

    if (_cubit.isClosed) return;

    _cubit.loadMoreCategoryProductsCancelToken[categoryId]?.cancel();

    if (loadMoreCategoryProductsResult.isLeft()) {
      final Failure failure = loadMoreCategoryProductsResult.swap().getOrElse(
        () => throw Exception(),
      );
      _cubit.emit(
        _cubit.state.copyWith(
          categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
            _cubit.state.categoryLoadMoreButtonsStatus,
          )..update(
            categoryId,
            (LoadMoreButtonStatus oldValue) =>
                ErrorButton(failure.message, nextPageToken),
          ),
        ),
      );
      return;
    }

    final ProductListAndLoadMoreEntity data = loadMoreCategoryProductsResult
        .getOrElse(() => throw Exception());
    _cubit.categoriesProducts[categoryId]!
        .getOrElse(() => throw Exception())
        .products
        .addAll(data.products);

    _cubit.emit(
      _cubit.state.copyWith(
        categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
          _cubit.state.categoryLoadMoreButtonsStatus,
        )..update(
          categoryId,
          (LoadMoreButtonStatus oldValue) => data.loadMoreButtonStatus,
        ),
      ),
    );
  }

  Future<void> getCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
  }) async {
    if (_cubit.isClosed) return;

    if (_cubit.getCategoriesProductsCancelTokens.containsKey(categoryId)) {
      if (!_cubit.getCategoriesProductsCancelTokens[categoryId]!.isCancelled) {
        return;
      }
      _cubit.getCategoriesProductsCancelTokens[categoryId] = CancelToken();
    } else {
      _cubit.getCategoriesProductsCancelTokens[categoryId] = CancelToken();
    }

    _cubit.categoriesProducts.remove(categoryId);
    _cubit.categoryScrollControllers[categoryId]?.dispose();
    _cubit.categoryScrollControllers.remove(categoryId);
    _cubit.emit(
      _cubit.state.copyWith(
        categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
          _cubit.state.categoryLoadMoreButtonsStatus,
        )..addAll({categoryId: LoadingButton()}),
      ),
    );

    final Either<Failure, ProductListAndLoadMoreEntity> result =
        await getCategoryProductsUseCase.call(
          partitionId: partitionId,
          brandId: brandId,
          categoryId: categoryId,
          cancelToken: _cubit.getCategoriesProductsCancelTokens[categoryId]!,
        );

    if (_cubit.isClosed) return;

    _cubit.getCategoriesProductsCancelTokens[categoryId]!.cancel();

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      _cubit.categoriesProducts.addAll({categoryId: Left(failure)});
      _cubit.emit(
        _cubit.state.copyWith(
          categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
            _cubit.state.categoryLoadMoreButtonsStatus,
          )..update(
            categoryId,
            (LoadMoreButtonStatus oldValue) => HideButton(),
          ),
        ),
      );
      return;
    }

    final data = result.getOrElse(() => throw Exception());
    _cubit.categoriesProducts.addAll({categoryId: Right(data)});
    _cubit.categoryScrollControllers[categoryId] = CustomScrollController(
      updateTopBarOffset: (double delta) => _cubit.updateTopBarOffset(delta),
    );

    _cubit.emit(
      _cubit.state.copyWith(
        categoryLoadMoreButtonsStatus: Map<String, LoadMoreButtonStatus>.of(
          _cubit.state.categoryLoadMoreButtonsStatus,
        )..update(
          categoryId,
          (LoadMoreButtonStatus oldValue) => data.loadMoreButtonStatus,
        ),
      ),
    );
  }

  void dispose() {
    _cubit.getCategoryCancelToken?.cancel();
    _cubit.loadMoreCategoryProductsCancelToken.forEach(
      (key, value) => value?.cancel(),
    );
    _cubit.getCategoriesProductsCancelTokens.forEach(
      (key, value) => value?.cancel(),
    );
  }
}
