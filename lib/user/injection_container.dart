import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/shared/features/google_maps/data/data_source/google_maps_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/google_maps/data/data_source/google_maps_remote_data_source_implementation.dart';
import 'package:shopping/shared/features/google_maps/data/repository_implementation/google_maps_repo_implementation.dart';
import 'package:shopping/shared/features/google_maps/domain/repository_abstraction/google_maps_repo_abstraction.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/get_searched_places_use_case.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/set_user_location_use_case.dart';
import 'package:shopping/shared/features/google_maps/location_services/get_user_current_position_helper.dart';
import 'package:shopping/shared/features/google_maps/location_services/location_helper.dart';
import 'package:shopping/shared/features/google_maps/network/google_maps_helper.dart';
import 'package:shopping/shared/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'package:shopping/shared/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/data/data_source/email_check_and_send_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/data/data_source/email_check_and_send_verification_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/data/repository_implementation/email_check_and_send_verification_repository_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/domain/use_cases/check_email_existence_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/domain/use_cases/send_email_verification_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/domain/use_cases/send_reset_password_email_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/network/email_check_and_send_verification_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/presentation/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/data_source/login_with_email_and_password_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/repository_implementation/login_with_email_and_password_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/network/login_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/phone_check_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/phone_check_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/phone_check_and_send_verification/data/repository_implementation/phone_check_and_send_verification_repository_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/phone_check_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/phone_check_and_send_verification/domain/use_cases/check_phone_existence_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/phone_check_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/phone_check_and_send_verification/network/phone_check_and_send_verification_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/phone_check_and_send_verification/presentation/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/data/data_source/refresh_token_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/data/repository_implementation/refresh_token_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/domain/repository_abstraction/refresh_token_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/domain/use_cases/refresh_token_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/network/refresh_token_helper.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/data/data_source/get_brand_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/data/data_source/get_brand_offers_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/data/repository_implementation/get_brand_offers_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/domain/repository_abstraction/get_brand_offers_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/domain/use_cases/get_brand_offers_use_case.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/network/get_brand_offers_helper.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/data/data_source/get_categories_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/data/data_source/get_categories_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/data/repository_implementation/get_categories_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/domain/repository_abstraction/get_categories_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/domain/use_cases/get_categories_use_case.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/network/get_categories_helper.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/data/data_source/get_category_products_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/data/data_source/get_category_products_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/data/repository_implementation/get_category_products_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/domain/repository_abstraction/get_category_products_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/domain/use_cases/get_category_products_use_case.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/network/get_category_products_helper.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/data/data_source/load_more_brand_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/data/data_source/load_more_brand_offers_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/data/repository_implementation/load_more_brand_offers_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/domain/repository_abstraction/load_more_brand_offers_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/domain/use_cases/load_more_brand_offers_use_case.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/network/load_more_brand_offers_helper.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/data/data_source/load_more_category_products_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/data/data_source/load_more_category_products_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/data/repository_implementation/load_more_category_products_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/domain/repository_abstraction/load_more_category_products_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/domain/use_cases/load_more_category_products_use_case.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/network/load_more_category_products_helper.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/data/repository_implementation/get_searched_products_and_offers_repo_implementation.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/domain/repository_abstraction/get_searched_products_and_offers_repo_abstraction.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/domain/use_cases/get_searched_products_and_offers_use_case.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/network/get_searched_products_and_offers_helper.dart';
import 'package:shopping/shared/network_services/dio_inspector.dart';
import 'package:shopping/shared/services/cache_helper.dart';
import 'package:shopping/shared/services/get_images_helper.dart';
import 'package:shopping/shared/services/permission_handler.dart';
import 'package:shopping/shared/services/secure_storage_helper.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/core/app_cubit/presentation/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/presentation/controller/app_states.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  /// Features

  /// AUTHENTICATION METHODS

  /// 1- Email Check And Send Verification

  sl.registerLazySingleton<CheckEmailExistenceUseCase>(
    () => CheckEmailExistenceUseCase(
      repoAbstraction: sl<EmailCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SendEmailVerificationUseCase>(
    () => SendEmailVerificationUseCase(
      repoAbstraction: sl<EmailCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SendResetPasswordEmailUseCase>(
    () => SendResetPasswordEmailUseCase(
      repoAbstraction: sl<EmailCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<EmailCheckAndSendVerificationRepositoryAbstraction>(
    () => EmailCheckAndSendVerificationRepositoryImplementation(
      remoteDataSourceAbstraction:
          sl<EmailCheckAndSendVerificationRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<
    EmailCheckAndSendVerificationRemoteDataSourceAbstraction
  >(
    () => EmailCheckAndSendVerificationRemoteDataSourceImplementation(
      helper: sl<EmailCheckAndSendVerificationHelper>(),
    ),
  );

  sl.registerLazySingleton<EmailCheckAndSendVerificationHelper>(
    () => EmailCheckAndSendVerificationHelper(dio: sl<Dio>()),
  );

  /// 2-Login With Email And Password

  sl.registerLazySingleton<LoginWithEmailAndPasswordUseCase>(
    () => LoginWithEmailAndPasswordUseCase(
      repoAbstraction: sl<LoginWithEmailAndPasswordRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<LoginWithEmailAndPasswordRepoAbstraction>(
    () => LoginWithEmailAndPasswordRepoImplementation(
      remoteDataSourceAbstraction:
          sl<LoginWithEmailAndPasswordRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<
    LoginWithEmailAndPasswordRemoteDataSourceAbstraction
  >(
    () => LoginWithEmailAndPasswordRemoteDataSourceImplementation(
      loginHelper: sl<LoginHelper>(),
    ),
  );

  sl.registerLazySingleton<LoginHelper>(() => LoginHelper(dio: sl<Dio>()));

  /// 3-Refresh Token

  sl.registerLazySingleton<RefreshTokenUseCase>(
    () =>
        RefreshTokenUseCase(repoAbstraction: sl<RefreshTokenRepoAbstraction>()),
  );

  sl.registerLazySingleton<RefreshTokenRepoAbstraction>(
    () => RefreshTokenRepoImplementation(
      remoteDataSourceAbstraction:
          sl<RefreshTokenRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<RefreshTokenRemoteDataSourceAbstraction>(
    () => RefreshTokenRemoteDataSourceImplementation(
      refreshTokenHelper: sl<RefreshTokenHelper>(),
    ),
  );

  sl.registerLazySingleton<RefreshTokenHelper>(
    () => RefreshTokenHelper(dio: sl<Dio>()),
  );

  /// 4-Phone Check And Send Verification

  sl.registerLazySingleton<SendPhoneVerificationUseCase>(
    () => SendPhoneVerificationUseCase(
      repoAbstraction: sl<PhoneCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<CheckPhoneExistenceUseCase>(
    () => CheckPhoneExistenceUseCase(
      repoAbstraction: sl<PhoneCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<PhoneCheckAndSendVerificationRepositoryAbstraction>(
    () => PhoneCheckAndSendVerificationRepositoryImplementation(
      remoteDataSourceAbstraction:
          sl<PhoneCheckAndSendVerificationRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<
    PhoneCheckAndSendVerificationRemoteDataSourceAbstraction
  >(
    () => PhoneCheckAndSendVerificationRemoteDataSourceImplementation(
      phoneCheckAndSendVerificationHelper:
          sl<PhoneCheckAndSendVerificationHelper>(),
    ),
  );

  sl.registerLazySingleton<PhoneCheckAndSendVerificationHelper>(
    () => PhoneCheckAndSendVerificationHelper(dio: sl<Dio>()),
  );

  /// BRAND METHODS

  /// 1- Get Categories
  sl.registerLazySingleton<GetCategoriesUseCase>(
    () => GetCategoriesUseCase(
      repositoryAbstraction: sl<GetCategoriesRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetCategoriesRepoAbstraction>(
    () => GetCategoriesRepoImplementation(
      remoteDataSourceAbstraction:
          sl<GetCategoriesRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetCategoriesRemoteDataSourceAbstraction>(
    () => GetCategoriesRemoteDataSourceImplementation(
      getCategoriesHelper: sl<GetCategoriesHelper>(),
    ),
  );

  sl.registerLazySingleton<GetCategoriesHelper>(
    () => GetCategoriesHelper(dio: sl<Dio>()),
  );

  /// 2- Get Category Products
  sl.registerLazySingleton<GetCategoryProductsUseCase>(
    () => GetCategoryProductsUseCase(
      repositoryAbstraction: sl<GetCategoryProductsRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetCategoryProductsRepoAbstraction>(
    () => GetCategoryProductsRepoImplementation(
      remoteDataSourceAbstraction:
          sl<GetCategoryProductsRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetCategoryProductsRemoteDataSourceAbstraction>(
    () => GetCategoryProductsRemoteDataSourceImplementation(
      getCategoryProductsHelper: sl<GetCategoryProductsHelper>(),
    ),
  );

  sl.registerLazySingleton<GetCategoryProductsHelper>(
    () => GetCategoryProductsHelper(dio: sl<Dio>()),
  );

  /// 3- Get Brand Offers

  sl.registerLazySingleton<GetBrandOffersUseCase>(
    () => GetBrandOffersUseCase(
      repositoryAbstraction: sl<GetBrandOffersRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetBrandOffersRepoAbstraction>(
    () => GetBrandOffersRepoImplementation(
      remoteDataSourceAbstraction:
          sl<GetBrandOffersRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetBrandOffersRemoteDataSourceAbstraction>(
    () => GetBrandOffersRemoteDataSourceImplementation(
      getBrandOffersHelper: sl<GetBrandOffersHelper>(),
    ),
  );

  sl.registerLazySingleton<GetBrandOffersHelper>(
    () => GetBrandOffersHelper(dio: sl<Dio>()),
  );

  /// 4- Load More Category Products

  sl.registerLazySingleton<LoadMoreCategoryProductsUseCase>(
    () => LoadMoreCategoryProductsUseCase(
      repositoryAbstraction: sl<LoadMoreCategoryProductsRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<LoadMoreCategoryProductsRepoAbstraction>(
    () => LoadMoreCategoryProductsRepoImplementation(
      remoteDataSourceAbstraction:
          sl<LoadMoreCategoryProductsRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<LoadMoreCategoryProductsRemoteDataSourceAbstraction>(
    () => LoadMoreCategoryProductsRemoteDataSourceImplementation(
      loadMoreCategoryProductsHelper: sl<LoadMoreCategoryProductsHelper>(),
    ),
  );

  sl.registerLazySingleton<LoadMoreCategoryProductsHelper>(
    () => LoadMoreCategoryProductsHelper(dio: sl<Dio>()),
  );

  /// 5- Load More Brand Offers

  sl.registerLazySingleton<LoadMoreBrandOffersUseCase>(
    () => LoadMoreBrandOffersUseCase(
      repositoryAbstraction: sl<LoadMoreBrandOffersRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<LoadMoreBrandOffersRepoAbstraction>(
    () => LoadMoreBrandOffersRepoImplementation(
      remoteDataSourceAbstraction:
          sl<LoadMoreBrandOffersRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<LoadMoreBrandOffersRemoteDataSourceAbstraction>(
    () => LoadMoreBrandOffersRemoteDataSourceImplementation(
      loadMoreBrandOffersHelper: sl<LoadMoreBrandOffersHelper>(),
    ),
  );

  sl.registerLazySingleton<LoadMoreBrandOffersHelper>(
    () => LoadMoreBrandOffersHelper(dio: sl<Dio>()),
  );

  /// GET SEARCHED PRODUCTS ADN OFFERS

  sl.registerLazySingleton<GetSearchedProductsAndOffersUseCase>(
    () => GetSearchedProductsAndOffersUseCase(
      repositoryAbstraction: sl<GetSearchedProductsAndOffersRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetSearchedProductsAndOffersRepoAbstraction>(
    () => GetSearchedProductsAndOffersRepoImplementation(
      remoteDataSourceAbstraction:
          sl<GetSearchedProductsAndOffersRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<
    GetSearchedProductsAndOffersRemoteDataSourceAbstraction
  >(
    () => GetSearchedProductsAndOffersRemoteDataSourceImplementation(
      getSearchedProductsAndOffersHelper:
          sl<GetSearchedProductsAndOffersHelper>(),
    ),
  );

  sl.registerLazySingleton<GetSearchedProductsAndOffersHelper>(
    () => GetSearchedProductsAndOffersHelper(dio: sl<Dio>()),
  );

  /// GOOGLE MAPS METHODS

  // Blocs
  sl.registerFactory<GoogleMapsCubit>(
    () => GoogleMapsCubit(
      getPlaceNameUseCase: sl<GetPlaceNameUseCase>(),
      getUserCurrentPositionUseCase: sl<GetUserCurrentPositionUseCase>(),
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
    () => GoogleMapsRepoImplementation(
      remoteDataSourceAbstraction: sl<GoogleMapsRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<GoogleMapsRemoteDataSourceAbstraction>(
    () => GoogleMapsRemoteDataSourceImplementation(
      googleMapsHelper: sl<GoogleMapsHelper>(),
      getUserCurrentPositionHelper: sl<GetUserCurrentPositionHelper>(),
    ),
  );

  sl.registerLazySingleton<GoogleMapsHelper>(
    () => GoogleMapsHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<LocationHelper>(
    () => LocationHelper(
      getCurrentPosition: () =>
          Geolocator.getCurrentPosition().timeout(const Duration(seconds: 25)),
    ),
  );

  // Helpers
  sl.registerLazySingleton<PermissionHandlerService>(
    () => PermissionHandlerService(),
  );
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
  sl.registerLazySingleton<GetImagesHelper>(
    () => GetImagesHelper(permissionHandler: sl<PermissionHandlerService>()),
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
        sl<AppCubit>().emit(
          TokenFailedState(previousState: sl<AppCubit>().state),
        );
        sl<CacheHelper>().removeData(key: sl<CacheHelper>().remindMe);
        sl<AppCubit>().logout();
      }),
    );
    return dio;
  });

  // Form fields
  sl.registerFactory<EmailFormFieldCubit>(() => EmailFormFieldCubit());
  sl.registerFactory<PasswordFormFieldCubit>(() => PasswordFormFieldCubit());
  sl.registerFactory<ConditionalEmailFormFieldCubit>(
    () => ConditionalEmailFormFieldCubit(
      checkEmailExistenceUseCase: sl<CheckEmailExistenceUseCase>(),
    ),
  );
  sl.registerFactory<PhoneFormFieldCubit>(
    () => PhoneFormFieldCubit(
      checkPhoneExistenceUseCase: sl<CheckPhoneExistenceUseCase>(),
    ),
  );
  sl.registerFactory<NameFormFieldCubit>(() => NameFormFieldCubit());
  sl.registerFactory<ConditionalNameFormFieldCubit>(
    () => ConditionalNameFormFieldCubit(),
  );
  sl.registerFactory<LocationFormFieldCubit>(() => LocationFormFieldCubit());
}
