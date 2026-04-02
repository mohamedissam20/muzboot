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
import 'package:shopping/shared/methods/authentication_methods/check_email_existence/data/data_source/check_email_existence_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/check_email_existence/data/data_source/check_email_existence_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/check_email_existence/data/repository_implementation/check_email_existence_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/check_email_existence/domain/repository_abstraction/check_email_existence_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/check_email_existence/domain/use_cases/check_email_existence_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/check_email_existence/network/check_email_existence_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/check_phone_existence/data/data_source/check_phone_existence_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/check_phone_existence/data/data_source/check_phone_existence_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/check_phone_existence/data/repository_implementation/check_phone_existence_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/check_phone_existence/domain/repository_abstraction/check_phone_existence_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/check_phone_existence/domain/use_cases/check_phone_existence_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/check_phone_existence/network/check_phone_existence_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/data/data_source/delete_account_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/data/data_source/delete_account_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/data/repository_implementation/delete_account_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/domain/repository_abstraction/delete_account_repository_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/domain/use_cases/delete_account_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/network/delete_account_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/data_source/login_with_email_and_password_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/repository_implementation/login_with_email_and_password_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/network/login_helper.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/data/data_source/get_brand_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/data/data_source/get_brand_offers_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/data/repository_implementation/get_brand_offers_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/domain/repository_abstraction/get_brand_offers_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_brand_offers/network/get_brand_offers_helper.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/data/data_source/get_categories_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/data/data_source/get_categories_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/data/repository_implementation/get_categories_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/domain/repository_abstraction/get_categories_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_categories/domain/use_cases/get_categories_use_case.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/data/data_source/get_category_products_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/data/data_source/get_category_products_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/data/repository_implementation/get_category_products_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/domain/repository_abstraction/get_category_products_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/get_category_products/domain/use_cases/get_category_products_use_case.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/data/data_source/load_more_brand_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/data/data_source/load_more_brand_offers_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/data/repository_implementation/load_more_brand_offers_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/domain/repository_abstraction/load_more_brand_offers_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_brand_offers/network/load_more_brand_offers_helper.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/data/data_source/load_more_category_products_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/data/data_source/load_more_category_products_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/data/repository_implementation/load_more_category_products_repo_implementation.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/domain/repository_abstraction/load_more_category_products_repo_abstraction.dart';
import 'package:shopping/shared/methods/brand_methods/load_more_category_products/domain/use_cases/load_more_category_products_use_case.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/data/repository_implementation/get_searched_products_and_offers_repo_implementation.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/domain/repository_abstraction/get_searched_products_and_offers_repo_abstraction.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/domain/use_cases/get_searched_products_and_offers_use_case.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_place_name/data/data_source/get_place_name_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_place_name/data/data_source/get_place_name_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_place_name/data/repository_implementation/get_place_name_repo_implementation.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_place_name/domain/repository_abstraction/get_place_name_repo_abstraction.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_place_name/domain/use_cases/get_place_name_use_case.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_place_name/network/get_place_name_helper.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_searched_places/data/data_source/get_searched_places_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_searched_places/data/data_source/get_searched_places_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_searched_places/data/repository_implementation/get_searched_places_repo_implementation.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_searched_places/domain/repository_abstraction/get_searched_places_repo_abstraction.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_searched_places/domain/use_cases/get_searched_places_use_case.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_user_current_position/data/data_source/get_user_current_position_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_user_current_position/data/data_source/get_user_current_position_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_user_current_position/data/repository_implementation/get_user_current_position_repo_implementation.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_user_current_position/domain/repository_abstraction/get_user_current_position_repo_abstraction.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_user_current_position/domain/use_cases/get_user_current_position_use_case.dart';
import 'package:shopping/shared/methods/google_maps_methods/set_user_location/data/data_source/set_user_location_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/google_maps_methods/set_user_location/data/data_source/set_user_location_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/google_maps_methods/set_user_location/data/repository_implementation/set_user_location_repo_implementation.dart';
import 'package:shopping/shared/methods/google_maps_methods/set_user_location/domain/repository_abstraction/set_user_location_repo_abstraction.dart';
import 'package:shopping/shared/methods/google_maps_methods/set_user_location/domain/use_cases/set_user_location_use_case.dart';
import 'package:shopping/shared/methods/google_maps_methods/set_user_location/network/set_user_location_helper.dart';
import 'package:shopping/shared/network_services/create_brand_helper.dart';
import 'package:shopping/shared/network_services/get_brand_offers_names_helper.dart';
import 'package:shopping/shared/network_services/get_brand_products_names_helper.dart';
import 'package:shopping/shared/network_services/get_partition_brands_names_helper.dart';
import 'package:shopping/shared/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'package:shopping/shared/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/shared/services/location_services/get_user_current_position_helper.dart';
import 'package:shopping/shared/services/location_services/location_helper.dart';
import 'package:shopping/shared/methods/google_maps_methods/get_searched_places/network/get_searched_places_helper.dart';
import 'package:shopping/shared/network_services/set_user_location_helper.dart';
import 'package:shopping/shared/network_services/submit_offer_helper.dart';
import 'package:shopping/shared/network_services/submit_product_helper.dart';
import 'package:shopping/shared/text_form_fields/conditional_email/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/phone/cubit/phone_form_field_cubit.dart';
import 'package:shopping/user/features/brand_items/use_cases/get_brand_offers_use_case.dart';
import 'package:shopping/user/features/brand_items/use_cases/load_more_brand_offers_use_case.dart';

import '../shared/methods/brand_methods/get_categories/network/get_categories_helper.dart';
import '../shared/methods/brand_methods/get_category_products/network/get_category_products_helper.dart';
import '../shared/methods/get_searched_products_and_offers/network/get_searched_products_and_offers_helper.dart';
import '../shared/methods/brand_methods/load_more_category_products/network/load_more_category_products_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/data/data_source/refresh_token_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/data/repository_implementation/refresh_token_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/domain/repository_abstraction/refresh_token_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/domain/use_cases/refresh_token_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/network/refresh_token_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/send_email_verification/data/data_source/send_email_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/send_email_verification/data/data_source/send_email_verification_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/send_email_verification/data/repository_implementation/send_email_verification_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/send_email_verification/domain/repository_abstraction/send_email_verification_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/send_email_verification/domain/use_cases/send_email_verification_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/send_email_verification/network/send_email_verification_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/send_phone_verification/data/data_source/send_phone_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/send_phone_verification/data/data_source/send_phone_verification_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/send_phone_verification/data/repository_implementation/send_phone_verification_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/send_phone_verification/domain/repository_abstraction/send_phone_verification_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/send_phone_verification/domain/use_cases/send_phone_verification_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/send_phone_verification/network/send_phone_verification_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/send_reset_password_email/data/data_source/send_reset_password_email_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/send_reset_password_email/data/data_source/send_reset_password_email_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/send_reset_password_email/data/repository_implementation/send_reset_password_email_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/send_reset_password_email/domain/repository_abstraction/send_reset_password_email_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/send_reset_password_email/domain/use_cases/send_reset_password_email_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/send_reset_password_email/network/send_reset_password_email_helper.dart';
import '../shared/services/cache_helper.dart';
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
  /// Shared Methods

  /// AUTHENTICATION METHODS

  /// 1- Check Email Existence

  sl.registerLazySingleton<CheckEmailExistenceUseCase>(
    () => CheckEmailExistenceUseCase(
      repoAbstraction: sl<CheckEmailExistenceRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<CheckEmailExistenceRepoAbstraction>(
    () => CheckEmailExistenceRepoImplementation(
      remoteDataSourceAbstraction:
          sl<CheckEmailExistenceRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<CheckEmailExistenceRemoteDataSourceAbstraction>(
    () => CheckEmailExistenceRemoteDataSourceImplementation(
      checkEmailExistenceHelper: sl<CheckEmailExistenceHelper>(),
    ),
  );

  sl.registerLazySingleton<CheckEmailExistenceHelper>(
    () => CheckEmailExistenceHelper(dio: sl<Dio>()),
  );

  /// check Phone Existence

  sl.registerLazySingleton<CheckPhoneExistenceUseCase>(
    () => CheckPhoneExistenceUseCase(
      repoAbstraction: sl<CheckPhoneExistenceRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<CheckPhoneExistenceRepoAbstraction>(
    () => CheckPhoneExistenceRepoImplementation(
      remoteDataSourceAbstraction:
          sl<CheckPhoneExistenceRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<CheckPhoneExistenceRemoteDataSourceAbstraction>(
    () => CheckPhoneExistenceRemoteDataSourceImplementation(
      checkPhoneExistenceHelper: sl<CheckPhoneExistenceHelper>(),
    ),
  );

  sl.registerLazySingleton<CheckPhoneExistenceHelper>(
    () => CheckPhoneExistenceHelper(dio: sl<Dio>()),
  );

  /// 3- Delete Account

  sl.registerLazySingleton<DeleteAccountUseCase>(
    () => DeleteAccountUseCase(repo: sl<DeleteAccountRepoAbstraction>()),
  );

  sl.registerLazySingleton<DeleteAccountRepoAbstraction>(
    () => DeleteAccountRepoImplementation(
      remoteDataSource: sl<DeleteAccountRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<DeleteAccountRemoteDataSourceAbstraction>(
    () => DeleteAccountRemoteDataSourceImplementation(
      helper: sl<DeleteAccountHelper>(),
    ),
  );

  sl.registerLazySingleton<DeleteAccountHelper>(
    () => DeleteAccountHelper(dio: sl<Dio>()),
  );

  /// Login With Email And Password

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

  /// Refresh Token

  sl.registerLazySingleton<RefreshTokenUseCase>(
    () => RefreshTokenUseCase(repoAbstraction: sl<RefreshTokenRepoAbstraction>()),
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

  /// Send Email Verification

  sl.registerLazySingleton<SendEmailVerificationUseCase>(
    () => SendEmailVerificationUseCase(
      repoAbstraction: sl<SendEmailVerificationRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SendEmailVerificationRepoAbstraction>(
    () => SendEmailVerificationRepoImplementation(
      remoteDataSourceAbstraction:
          sl<SendEmailVerificationRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SendEmailVerificationRemoteDataSourceAbstraction>(
    () => SendEmailVerificationRemoteDataSourceImplementation(
      sendEmailVerificationHelper: sl<SendEmailVerificationHelper>(),
    ),
  );

  sl.registerLazySingleton<SendEmailVerificationHelper>(
    () => SendEmailVerificationHelper(dio: sl<Dio>()),
  );

  /// Send Phone Verification

  sl.registerLazySingleton<SendPhoneVerificationUseCase>(
    () => SendPhoneVerificationUseCase(
      repoAbstraction: sl<SendPhoneVerificationRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SendPhoneVerificationRepoAbstraction>(
    () => SendPhoneVerificationRepoImplementation(
      remoteDataSourceAbstraction:
          sl<SendPhoneVerificationRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SendPhoneVerificationRemoteDataSourceAbstraction>(
    () => SendPhoneVerificationRemoteDataSourceImplementation(
      sendPhoneVerificationHelper: sl<SendPhoneVerificationHelper>(),
    ),
  );

  sl.registerLazySingleton<SendPhoneVerificationHelper>(
    () => SendPhoneVerificationHelper(dio: sl<Dio>()),
  );

  /// Send Reset Password Email

  sl.registerLazySingleton<SendResetPasswordEmailUseCase>(
    () => SendResetPasswordEmailUseCase(
      repoAbstraction: sl<SendResetPasswordEmailRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SendResetPasswordEmailRepoAbstraction>(
    () => SendResetPasswordEmailRepoImplementation(
      remoteDataSourceAbstraction:
          sl<SendResetPasswordEmailRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SendResetPasswordEmailRemoteDataSourceAbstraction>(
    () => SendResetPasswordEmailRemoteDataSourceImplementation(
      sendResetPasswordEmailHelper: sl<SendResetPasswordEmailHelper>(),
    ),
  );

  sl.registerLazySingleton<SendResetPasswordEmailHelper>(
    () => SendResetPasswordEmailHelper(dio: sl<Dio>()),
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

  /// 1- Get Place Name

  sl.registerLazySingleton<GetPlaceNameUseCase>(
    () =>
        GetPlaceNameUseCase(repoAbstraction: sl<GetPlaceNameRepoAbstraction>()),
  );

  sl.registerLazySingleton<GetPlaceNameRepoAbstraction>(
    () => GetPlaceNameRepoImplementation(
      remoteDataSourceAbstraction:
          sl<GetPlaceNameRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetPlaceNameRemoteDataSourceAbstraction>(
    () => GetPlaceNameRemoteDataSourceImplementation(
      getPlaceNameHelper: sl<GetPlaceNameHelper>(),
    ),
  );

  sl.registerLazySingleton<GetPlaceNameHelper>(
    () => GetPlaceNameHelper(dio: sl<Dio>()),
  );

  /// 2- Get Searched Places

  sl.registerLazySingleton<GetSearchedPlacesUseCase>(
    () => GetSearchedPlacesUseCase(
      repoAbstraction: sl<GetSearchedPlacesRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetSearchedPlacesRepoAbstraction>(
    () => GetSearchedPlacesRepoImplementation(
      remoteDataSourceAbstraction:
          sl<GetSearchedPlacesRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetSearchedPlacesRemoteDataSourceAbstraction>(
    () => GetSearchedPlacesRemoteDataSourceImplementation(
      getSearchedPlacesHelper: sl<GetSearchedPlacesHelper>(),
    ),
  );

  sl.registerLazySingleton<GetSearchedPlacesHelper>(
    () => GetSearchedPlacesHelper(dio: sl<Dio>()),
  );

  /// 3- Get User Current Position

  sl.registerLazySingleton<GetUserCurrentPositionUseCase>(
    () => GetUserCurrentPositionUseCase(
      repoAbstraction: sl<GetUserCurrentPositionRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetUserCurrentPositionRepoAbstraction>(
    () => GetUserCurrentPositionRepoImplementation(
      remoteDataSourceAbstraction:
          sl<GetUserCurrentPositionRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetUserCurrentPositionRemoteDataSourceAbstraction>(
    () => GetUserCurrentPositionRemoteDataSourceImplementation(
      getUserCurrentPositionHelper: sl<GetUserCurrentPositionHelper>(),
    ),
  );

  sl.registerLazySingleton<GetUserCurrentPositionHelper>(() {
    return GetUserCurrentPositionHelper(
      permissionHandler: sl<PermissionHandlerService>(),
      locationHelper: sl<LocationHelper>(),
    );
  });

  /// 4- Set User Location

  sl.registerLazySingleton<SetUserLocationUseCase>(
    () => SetUserLocationUseCase(
      repoAbstraction: sl<SetUserLocationRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SetUserLocationRepoAbstraction>(
    () => SetUserLocationRepoImplementation(
      remoteDataSourceAbstraction:
          sl<SetUserLocationRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SetUserLocationRemoteDataSourceAbstraction>(
    () => SetUserLocationRemoteDataSourceImplementation(
      setUserLocationHelper: sl<SetUserLocationHelper>(),
    ),
  );

  sl.registerLazySingleton<SetUserLocationHelper>(
    () => SetUserLocationHelper(dio: sl<Dio>()),
  );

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

  sl.registerLazySingleton<GetBrandProductsNamesHelper>(
    () => GetBrandProductsNamesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<SubmitProductHelper>(
    () => SubmitProductHelper(dio: sl<Dio>()),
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
