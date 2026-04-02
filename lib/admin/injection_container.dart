import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/admin/features/add_product/data/data_source/add_product_remote_data_source_implementation.dart';
import 'package:shopping/admin/features/add_product/data/repository_implementation/add_product_repository_implementation.dart';
import 'package:shopping/admin/features/add_product/domain/repository_abstraction/add_product_repository_abstraction.dart';
import 'package:shopping/admin/features/add_product/domain/use_cases/add_product_get_categories_use_case.dart';
import 'package:shopping/admin/features/add_product/domain/use_cases/get_brand_products_names_use_case.dart';
import 'package:shopping/admin/features/add_product/domain/use_cases/submit_product_use_case.dart';
import 'package:shopping/admin/features/add_product/presentation/controller/add_product_cubit.dart';
import 'package:shopping/admin/features/create_brand/domain/use_cases/create_brand_use_case.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_cubit.dart';
import 'package:shopping/admin/features/submit_offer/data/data_source/submit_offer_remote_data_source_implementation.dart';
import 'package:shopping/shared/network_services/create_brand_helper.dart';
import 'package:shopping/shared/network_services/get_brand_offers_names_helper.dart';
import 'package:shopping/shared/network_services/get_brand_products_names_helper.dart';
import 'package:shopping/shared/network_services/get_partition_brands_names_helper.dart';
import 'package:shopping/shared/features/google_maps/data/data_source/google_maps_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/google_maps/data/data_source/google_maps_remote_data_source_implement.dart';
import 'package:shopping/shared/features/google_maps/data/repo_impl/google_maps_repo_implement.dart';
import 'package:shopping/shared/features/google_maps/domain/repo_abstraction/google_maps_repo_abstraction.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/get_searched_places_use_case.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/set_user_location_use_case.dart';
import 'package:shopping/shared/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'package:shopping/shared/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/shared/services/location_services/get_user_current_position_helper.dart';
import 'package:shopping/shared/services/location_services/location_helper.dart';
import 'package:shopping/shared/network_services/get_place_name_helper.dart';
import 'package:shopping/shared/network_services/get_searched_places_helper.dart';
import 'package:shopping/shared/network_services/set_user_location_helper.dart';
import 'package:shopping/shared/network_services/submit_offer_helper.dart';
import 'package:shopping/shared/network_services/submit_product_helper.dart';
import 'package:shopping/shared/text_form_fields/conditional_email/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/phone/cubit/phone_form_field_cubit.dart';

import '../shared/components/methods/brand_methods/get_categories/network/get_categories_helper.dart';
import '../shared/components/methods/brand_methods/get_category_products/network/get_category_products_helper.dart';
import '../shared/components/methods/get_searched_products_and_offers/network/get_searched_products_and_offers_helper.dart';
import '../shared/components/methods/brand_methods/load_more_category_products/network/load_more_category_products_helper.dart';
import '../shared/components/methods/authentication_methods/refresh_token/network/refresh_token_helper.dart';
import '../shared/services/cache_helper.dart';
import '../shared/features/brand_items/data/brand_items_remote_data_source_abstraction.dart';
import '../shared/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';
import '../shared/features/brand_items/domain/use_ceses/get_categories_use_case.dart';
import '../shared/features/brand_items/domain/use_ceses/get_category_products_use_case.dart';
import '../shared/features/brand_items/domain/use_ceses/get_searched_products_and_offers_use_case.dart';
import '../shared/features/brand_items/domain/use_ceses/load_more_category_products_use_case.dart';
import '../shared/services/get_images_helper.dart';
import '../shared/components/loading_dialog.dart';
import '../shared/network_services/dio_inspector.dart';
import '../shared/network_services/get_partition_brands_emails_helper.dart';
import '../shared/network_services/get_partition_brands_phones_helper.dart';
import '../shared/services/permission_handler.dart';
import '../shared/services/secure_storage_helper.dart';
import '../shared/text_form_fields/price/cubit/price_form_field_cubit.dart';
import 'features/add_offer/data/data_source/add_offer_remote_data_source_implementation.dart';
import 'features/add_offer/data/repository_abstraction/add_offer_repository_implementation.dart';
import 'features/add_offer/presentation/controller/add_offer_cubit.dart';
import 'features/add_product/data/data_source/add_product_remote_data_source_abstraction.dart';
import 'features/create_brand/data/data_source/create_brand_remote_data_source_abstraction.dart';
import 'features/create_brand/data/data_source/create_brand_remote_data_source_implementation.dart';
import 'features/create_brand/data/repository_implementation/create_brand_repository_implementation.dart';
import 'features/create_brand/domain/repository_abstraction/create_brand_repository_abstraction.dart';
import 'features/create_brand/domain/use_cases/get_partition_brands_emails_use_case.dart';
import 'features/create_brand/domain/use_cases/get_partition_brands_names_use_case.dart';
import 'features/create_brand/domain/use_cases/get_partition_brands_phones_use_case.dart';
import 'features/submit_offer/data/data_source/submit_offer_remote_data_source_abstraction.dart';
import 'features/submit_offer/data/repository_implementation/submit_offer_repository_implementation.dart';
import 'features/submit_offer/domain/repository_abstraction/submit_offer_repository_abstraction.dart';
import 'features/submit_offer/domain/use_cases/get_brand_offers_names_use_case.dart';
import 'features/submit_offer/domain/use_cases/submit_offer_use_case.dart';
import 'features/submit_offer/presentation/controller/submit_offer_cubit.dart';
import 'features/set_delivery_zones/controller/set_delivery_zones_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  /// Features

  /// 0- Add Product

  // Bloc
  sl.registerFactory<AddProductCubit>(
    () => AddProductCubit(
      addProductGetCategoriesUseCase: sl<AddProductGetCategoriesUseCase>(),
      getBrandProductsNamesUseCase: sl<GetBrandProductsNamesUseCase>(),
      submitProductUseCase: sl<SubmitProductUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<AddProductGetCategoriesUseCase>(
    () => AddProductGetCategoriesUseCase(
      repositoryAbstraction: sl<AddProductRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetBrandProductsNamesUseCase>(
    () => GetBrandProductsNamesUseCase(
      repositoryAbstraction: sl<AddProductRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<SubmitProductUseCase>(
    () => SubmitProductUseCase(
      repositoryAbstraction: sl<AddProductRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<AddProductRepositoryAbstraction>(
    () => AddProductRepositoryImplementation(
      addProductRemoteDataSourceAbstraction:
          sl<AddProductRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<AddProductRemoteDataSourceAbstraction>(
    () => AddProductRemoteDataSourceImplementation(
      getCategoriesHelper: sl<GetCategoriesHelper>(),
      getBrandProductsNamesHelper: sl<GetBrandProductsNamesHelper>(),
      submitProductHelper: sl<SubmitProductHelper>(),
    ),
  );

  /// 1- Add Offer

  // Bloc
  sl.registerFactory<AddOfferCubit>(
    () => AddOfferCubit(
      getCategoriesUseCase: sl<GetCategoriesUseCase>(),
      getCategoryProductsUseCase: sl<GetCategoryProductsUseCase>(),
      loadMoreCategoryProductsUseCase: sl<LoadMoreCategoryProductsUseCase>(),
      getSearchedProductsAndOffersUseCase:
          sl<GetSearchedProductsAndOffersUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetCategoriesUseCase>(
    () => GetCategoriesUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetCategoryProductsUseCase>(
    () => GetCategoryProductsUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<LoadMoreCategoryProductsUseCase>(
    () => LoadMoreCategoryProductsUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetSearchedProductsAndOffersUseCase>(
    () => GetSearchedProductsAndOffersUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<BrandItemsRepositoryAbstraction>(
    () => AddOfferRepositoryImplementation(
      brandItemsRemoteDataSourceAbstraction:
          sl<BrandItemsRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<BrandItemsRemoteDataSourceAbstraction>(
    () => AddOfferRemoteDataSourceImplementation(
      getCategoriesHelper: sl<GetCategoriesHelper>(),
      getCategoryProductsHelper: sl<GetCategoryProductsHelper>(),
      loadMoreCategoryProductsHelper: sl<LoadMoreCategoryProductsHelper>(),
      getSearchedProductsAndOffersHelper:
          sl<GetSearchedProductsAndOffersHelper>(),
    ),
  );

  /// 2- Submit Offer

  // Bloc
  sl.registerFactory<SubmitOfferCubit>(
    () => SubmitOfferCubit(
      getBrandOffersNamesUseCase: sl<GetBrandOffersNamesUseCase>(),
      submitOfferUseCase: sl<SubmitOfferUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetBrandOffersNamesUseCase>(
    () => GetBrandOffersNamesUseCase(
      repositoryAbstraction: sl<SubmitOfferRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<SubmitOfferUseCase>(
    () => SubmitOfferUseCase(
      repositoryAbstraction: sl<SubmitOfferRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<SubmitOfferRepositoryAbstraction>(
    () => SubmitOfferRepositoryImplementation(
      remoteDataSourceAbstraction: sl<SubmitOfferRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<SubmitOfferRemoteDataSourceAbstraction>(
    () => SubmitOfferRemoteDataSourceImplementation(
      getBrandOffersNamesHelper: sl<GetBrandOffersNamesHelper>(),
      submitOfferHelper: sl<SubmitOfferHelper>(),
    ),
  );

  /// 3- Create Brand

  // Bloc
  sl.registerFactory<CreateBrandCubit>(
    () => CreateBrandCubit(
      createBrandUseCase: sl<CreateBrandUseCase>(),
      getPartitionBrandsNamesUseCase: sl<GetPartitionBrandsNamesUseCase>(),
      getPartitionBrandsEmailsUseCase: sl<GetPartitionBrandsEmailsUseCase>(),
      getPartitionBrandsPhonesUseCase: sl<GetPartitionBrandsPhonesUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<CreateBrandUseCase>(
    () => CreateBrandUseCase(
      repositoryAbstraction: sl<CreateBrandRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetPartitionBrandsNamesUseCase>(
    () => GetPartitionBrandsNamesUseCase(
      repositoryAbstraction: sl<CreateBrandRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetPartitionBrandsEmailsUseCase>(
    () => GetPartitionBrandsEmailsUseCase(
      repositoryAbstraction: sl<CreateBrandRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetPartitionBrandsPhonesUseCase>(
    () => GetPartitionBrandsPhonesUseCase(
      repositoryAbstraction: sl<CreateBrandRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<CreateBrandRepositoryAbstraction>(
    () => CreateBrandRepositoryImplementation(
      remoteDataSourceAbstraction: sl<CreateBrandRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<CreateBrandRemoteDataSourceAbstraction>(
    () => CreateBrandRemoteDataSourceImplementation(
      createBrandHelper: sl<CreateBrandHelper>(),
      getPartitionBrandsNamesHelper: sl<GetPartitionBrandsNamesHelper>(),
      getPartitionBrandsEmailsHelper: sl<GetPartitionBrandsEmailsHelper>(),
      getPartitionBrandsPhonesHelper: sl<GetPartitionBrandsPhonesHelper>(),
    ),
  );

  /// 5- Set Delivery Zones

  // Bloc
  sl.registerFactory<SetDeliveryZonesCubit>(() => SetDeliveryZonesCubit());

  /// 4-Google Maps

  // Blocs
  sl.registerFactory<GoogleMapsCubit>(
    () => GoogleMapsCubit(
      getPlaceNameUseCase: sl<GetPlaceNameUseCase>(),
      getUserCurrentPositionUseCase: sl<GetUserCurrentPositionUseCase>(),
      setUserLocationUseCase: sl<SetUserLocationUseCase>(),
    ),
  );
  sl.registerFactory<SearchLocationCubit>(
    () => SearchLocationCubit(
      getSearchedPlacesUseCase: sl<GetSearchedPlacesUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetPlaceNameUseCase>(
    () => GetPlaceNameUseCase(repoAbstraction: sl<GoogleMapsRepoAbstraction>()),
  );
  sl.registerLazySingleton<GetSearchedPlacesUseCase>(
    () => GetSearchedPlacesUseCase(
      repoAbstraction: sl<GoogleMapsRepoAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetUserCurrentPositionUseCase>(
    () => GetUserCurrentPositionUseCase(
      repoAbstraction: sl<GoogleMapsRepoAbstraction>(),
    ),
  );
  sl.registerLazySingleton<SetUserLocationUseCase>(
    () => SetUserLocationUseCase(
      repoAbstraction: sl<GoogleMapsRepoAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<GoogleMapsRepoAbstraction>(
    () => GoogleMapsRepoImplement(
      googleMapsRemoteDataSourceAbstraction:
          sl<GoogleMapsRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<GoogleMapsRemoteDataSourceAbstraction>(
    () => GoogleMapsRemoteDataSourceImplement(
      getUserCurrentPositionHelper: sl<GetUserCurrentPositionHelper>(),
      getPlaceNameHelper: sl<GetPlaceNameHelper>(),
      getSearchedPlacesHelper: sl<GetSearchedPlacesHelper>(),
      setUserLocationHelper: sl<SetUserLocationHelper>(),
    ),
  );

  /// Core

  // Local Data helpers
  final SharedPreferences sharedPreferences =
      await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<CacheHelper>(
    () => CacheHelper(sharedPreferences: sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<SecureStorageHelper>(
    () => SecureStorageHelper(flutterSecureStorage: FlutterSecureStorage()),
  );

  // Remote Data helpers
  sl.registerLazySingleton<Dio>(() {
    final Dio dio = Dio(
      BaseOptions(
        receiveDataWhenStatusError: true,
        sendTimeout: const Duration(seconds: 20),
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
    dio.interceptors.add(
      ExpiredTokenInspector(dio, () {
        /*logout*/
      }),
    );
    return dio;
  });

  sl.registerLazySingleton<RefreshTokenHelper>(
    () => RefreshTokenHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetCategoriesHelper>(
    () => GetCategoriesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetBrandProductsNamesHelper>(
    () => GetBrandProductsNamesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<SubmitProductHelper>(
    () => SubmitProductHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetCategoryProductsHelper>(
    () => GetCategoryProductsHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<LoadMoreCategoryProductsHelper>(
    () => LoadMoreCategoryProductsHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetSearchedProductsAndOffersHelper>(
    () => GetSearchedProductsAndOffersHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetBrandOffersNamesHelper>(
    () => GetBrandOffersNamesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<SubmitOfferHelper>(
    () => SubmitOfferHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<CreateBrandHelper>(
    () => CreateBrandHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetPartitionBrandsNamesHelper>(
    () => GetPartitionBrandsNamesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetPartitionBrandsEmailsHelper>(
    () => GetPartitionBrandsEmailsHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetPartitionBrandsPhonesHelper>(
    () => GetPartitionBrandsPhonesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetPlaceNameHelper>(
    () => GetPlaceNameHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetSearchedPlacesHelper>(
    () => GetSearchedPlacesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<SetUserLocationHelper>(
    () => SetUserLocationHelper(dio: sl<Dio>()),
  );

  // Helpers
  sl.registerLazySingleton<PermissionHandlerService>(
    () => PermissionHandlerService(),
  );
  sl.registerLazySingleton<GetImagesHelper>(
    () => GetImagesHelper(permissionHandler: sl<PermissionHandlerService>()),
  );

  sl.registerLazySingleton<LoadingDialog>(() => LoadingDialog());
  sl.registerLazySingleton<LocationHelper>(
    () => LocationHelper(
      getCurrentPosition: () =>
          Geolocator.getCurrentPosition().timeout(const Duration(seconds: 25)),
    ),
  );
  sl.registerLazySingleton<GetUserCurrentPositionHelper>(() {
    return GetUserCurrentPositionHelper(
      permissionHandler: sl<PermissionHandlerService>(),
      locationHelper: sl<LocationHelper>(),
    );
  });

  // Form fields
  sl.registerFactory<PriceFormFieldCubit>(() => PriceFormFieldCubit());
  sl.registerFactory<ConditionalNameFormFieldCubit>(
    () => ConditionalNameFormFieldCubit(),
  );
  sl.registerFactory<ConditionalEmailFormFieldCubit>(
    () => ConditionalEmailFormFieldCubit(),
  );
  sl.registerFactory<EmailFormFieldCubit>(() => EmailFormFieldCubit());
  sl.registerFactory<PhoneFormFieldCubit>(() => PhoneFormFieldCubit());
  sl.registerFactory<LocationFormFieldCubit>(() => LocationFormFieldCubit());
  sl.registerFactory<PasswordFormFieldCubit>(() => PasswordFormFieldCubit());
}
