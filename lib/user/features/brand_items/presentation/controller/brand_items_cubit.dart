import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/admin/injection_container.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/brand_items/data/models/category_model.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_category_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';

import '../../../../core/failures/failure.dart';
import 'handlers/brand_items_handler.dart';

class BrandItemsData {
  final List<CategoryEntity> categories;
  final Map<String, Either<Failure, ProductListAndLoadMoreEntity>>
  categoriesProducts;

  BrandItemsData({required this.categories, required this.categoriesProducts});
}

class BrandItemsCubit extends Cubit<BrandItemsStates> {
  final GetCategoryUseCase getCategoryUseCase;
  final LoadMoreCategoryProductsUseCase loadMoreCategoryProductsUseCase;
  final GetCategoryProductsUseCase getCategoryProductsUseCase;

  late final BrandItemsHandler brandItemsHandler;

  BrandItemsCubit({
    required this.getCategoryUseCase,
    required this.loadMoreCategoryProductsUseCase,
    required this.getCategoryProductsUseCase,
  }) : super(BrandItemsStates.initial()) {
    brandItemsHandler = BrandItemsHandler(
      this,
      getCategoryUseCase: getCategoryUseCase,
      loadMoreCategoryProductsUseCase: loadMoreCategoryProductsUseCase,
      getCategoryProductsUseCase: getCategoryProductsUseCase,
    );
  }

  CancelToken? getCategoryCancelToken;
  Map<String, CancelToken?> loadMoreCategoryProductsCancelToken = {};
  Map<String, CancelToken?> getCategoriesProductsCancelTokens = {};

  List<CategoryEntity> categories = [];
  Map<String, Either<Failure, ProductListAndLoadMoreEntity>>
  categoriesProducts = {};
  Map<String, CustomScrollController> categoryScrollControllers = {};
  double floatingHeaderHeight = 0.0;

  @override
  void emit(BrandItemsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    brandItemsHandler.dispose();
    for (final controller in categoryScrollControllers.values) {
      controller.dispose();
    }
    await super.close();
  }

  Future<void> addProduct({required BrandEntity brandEntity}) async {
    final BrandModel brandModel = BrandModel.fromEntity(brandEntity);
    final PartitionModel partitionModel = PartitionModel.fromEntity(
      brandModel.brandPartition,
    );
    final CategoryModel categoryModel = CategoryModel.fromEntity(
      CategoryEntity(
        categoryId: '123456',
        categoryName: 'messi',
        categoryImageURL: 'https://lqvuynmnfdlmgieuzrls.supabase.co/storage/v1/object/public/furniture-1a005.appspot.com/partitions_images/123123/brands_images/ijOgnVDu2pRbURTHBvDak3UfUVs2/categories_images/05soccer-messi-mediumSquareAt3X.jpg',
        categoryPartition: partitionModel,
        categoryBrand: brandModel,
      ),
    );

    final List<String> productImages = [
      'https://live.staticflickr.com/7354/10600521275_c1a8b57585_z.jpg',
      'https://public.bnbstatic.com/image-proxy/rs_lg_webp/static/content/square/images/4f14f172f6614c8a95fa33058ea6df20.jpg',
    ];

    final String productId = FirestoreMapper.firestoreAutoId();
    final Map<String, dynamic> baseFields = {
      ProductModel.productIdEndPoint: FirestoreMapper.firestoreValue(productId),
      ProductModel.productFullStarsEndPoint: FirestoreMapper.firestoreValue(0),
      ProductModel.productHalfStarsEndPoint: FirestoreMapper.firestoreValue(0),
      ProductModel.productEmptyStarsEndPoint: FirestoreMapper.firestoreValue(5),
      ProductModel.productDescriptionEndPoint: FirestoreMapper.firestoreValue(
        'PRODUCT10 DESCRIPTION',
      ),
      ProductModel.productNameEndPoint: FirestoreMapper.firestoreValue(
        'PRODUCT10 NAME',
      ),
      ProductModel.productPriceEndPoint: FirestoreMapper.firestoreValue(12),
      ProductModel.productSpecifiesEndPoint: FirestoreMapper.firestoreValue({
        'specify1': ['option1', 'option2', 'option3'],
        'specify2': ['option1', 'option2', 'option3'],
      }),
      ProductModel.productAdditionsEndPoint: FirestoreMapper.firestoreValue({
        'addition1': 50,
        'addition2': 100,
        'addition3': 150,
      }),
      ProductModel.productMaxPiecesEndPoint: FirestoreMapper.firestoreValue(10),
      ProductModel.productBrandEndPoint: FirestoreMapper.firestoreValue(
        brandModel.toMap(),
      ),
      ProductModel.productPartitionEndPoint: FirestoreMapper.firestoreValue(
        partitionModel.toMap(),
      ),
      ProductModel.productCategoryEndPoint: FirestoreMapper.firestoreValue(
        categoryModel.toMap(),
      ),
      ProductModel.productImagesEndPoint: FirestoreMapper.firestoreValue(
        productImages,
      ),
    };

    final Map<String, dynamic> data = {'fields': baseFields};

    await sl<DioHelper>().post(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/123123/${ServerEndPoints.brandsCollection}/ijOgnVDu2pRbURTHBvDak3UfUVs2/${ServerEndPoints.categoriesCollection}/123456/${ServerEndPoints.productsCollection}',
      queryParameters: {'documentId': productId},
      data: data,
      cancelToken: CancelToken(),
      jwt: JwtType.stored,
    );
  }

  Future<void> getCategories({
    required String partitionId,
    required BrandEntity brandEntity,
  }) => brandItemsHandler.getCategories(
    partitionId: partitionId,
    brandEntity: brandEntity,
  );

  Future<void> loadMoreCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
    required String nextPageToken,
  }) => brandItemsHandler.loadMoreCategoryProducts(
    partitionId: partitionId,
    brandId: brandId,
    categoryId: categoryId,
    nextPageToken: nextPageToken,
  );

  Future<void> selectCategory({
    required String partitionId,
    required String brandId,
    required String categoryId,
  }) async {
    emit(state.copyWith(selectedCategory: categoryId));
    syncTopBarOffset(categoryScrollControllers[categoryId]);
    if (!categoriesProducts.containsKey(categoryId) ||
        (categoriesProducts.containsKey(categoryId) &&
            categoriesProducts[categoryId]!.isLeft())) {
      await getCategoryProducts(
        partitionId: partitionId,
        brandId: brandId,
        categoryId: categoryId,
      );
    }
  }

  Future<void> getCategoryProducts({
    required String partitionId,
    required String brandId,
    required String categoryId,
  }) => brandItemsHandler.getCategoryProducts(
    partitionId: partitionId,
    brandId: brandId,
    categoryId: categoryId,
  );

  void searchState() {
    if (!state.isSearchState) {
      emit(state.copyWith(isSearchState: true));
    }
  }

  void cancelSearchState() {
    FocusManager.instance.primaryFocus!.unfocus();
    syncTopBarOffset(categoryScrollControllers[state.selectedCategory]);
    emit(state.copyWith(isSearchState: false));
  }

  void updateFloatingHeaderHeight(double height) {
    floatingHeaderHeight = height;
  }

  void updateTopBarOffset(double delta) {
    double newOffset = state.topBarOffset - delta;
    double max = floatingHeaderHeight;
    if (newOffset > 0.0) newOffset = 0.0;
    if (newOffset < -max) newOffset = -max;

    if (newOffset != state.topBarOffset) {
      emit(state.copyWith(topBarOffset: newOffset));
    }
  }

  void syncTopBarOffset(CustomScrollController? persistingScrollController) {
    double newTabOffset =
        persistingScrollController?.scrollControllerOffset ?? 0.0;
    double currentTopBar = state.topBarOffset;
    double minRequiredOffset = -newTabOffset;

    if (currentTopBar < minRequiredOffset) {
      emit(
        state.copyWith(
          topBarOffset: minRequiredOffset > 0.0 ? 0.0 : minRequiredOffset,
        ),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (persistingScrollController != null &&
          persistingScrollController.hasClients) {
        persistingScrollController.jumpTo(
          persistingScrollController.scrollControllerOffset,
        );
      }
    });
  }
}

class CustomScrollController extends ScrollController {
  void Function(double) updateTopBarOffset;
  double scrollControllerOffset;

  CustomScrollController({
    required this.updateTopBarOffset,
    this.scrollControllerOffset = 0.0,
  }) {
    addListener(() {
      if (hasClients) {
        double delta = offset - scrollControllerOffset;
        updateTopBarOffset(delta);
        scrollControllerOffset = offset;
      }
    });
  }
}
