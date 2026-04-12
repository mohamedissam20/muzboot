import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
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
import 'package:shopping/shared/methods/authentication_methods/deletes/data/data_source/deletes_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/data/data_source/deletes_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/data/repository_implementation/deletes_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/repository_abstraction/deletes_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/use_cases/delete_auth_account_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/use_cases/delete_document_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/use_cases/delete_image_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/network/deletes_helper.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/data/data_source/email_check_and_send_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/data/data_source/email_check_and_send_verification_remote_data_source_implementation.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/data/repository_implementation/email_check_and_send_verification_repository_implementation.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/domain/use_cases/check_email_existence_use_case.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/domain/use_cases/send_email_verification_use_case.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/domain/use_cases/send_reset_password_email_use_case.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/network/email_check_and_send_verification_helper.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/check_email/controller/check_email_cubit.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/data_source/login_with_email_and_password_remote_data_source_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/repository_implementation/login_with_email_and_password_repo_implementation.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/network/login_helper.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_implementation.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/data/repository_implementation/phone_check_and_send_verification_repository_implementation.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/domain/use_cases/check_phone_existence_use_case.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/network/phone_check_and_send_verification_helper.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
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
import 'package:shopping/user/features/brands/network/get_brands_helper.dart';
import 'package:shopping/user/features/edit_profile/network/submit_edit_helper.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/reposetory_abstraction/add_to_cart_repository_abstraction.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/add_offer_to_cart_use_case.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/add_product_to_cart_use_case.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/check_cart_offer_existence_use_case.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/check_cart_product_existence_use_case.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/check_offer_existence_use_case.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/check_product_existence_use_case.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/increase_cart_offer_quantity_use_case.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/increase_cart_product_quantity_use_case.dart';
import 'package:shopping/user/core/features/add_to_cart/network/add_to_cart_helper.dart';
import 'package:shopping/user/core/features/add_to_cart/presentation/select_item/offer/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/add_to_cart/presentation/select_item/product/controller/select_product_cubit.dart';
import 'package:shopping/user/core/methods/get_user_data/data/data_source/get_user_data_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/methods/get_user_data/data/data_source/get_user_data_remote_data_source_implementation.dart';
import 'package:shopping/user/core/methods/get_user_data/data/repository_implementation/get_user_data_repository_implementation.dart';
import 'package:shopping/user/core/methods/get_user_data/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/methods/get_user_data/network/get_user_data_helper.dart';
import 'package:shopping/user/features/cart/network/cart_helper.dart';
import 'package:shopping/user/core/app_cubit/network/like_helper.dart';
import 'package:shopping/shared/services/cache_helper.dart';
import 'package:shopping/shared/services/get_images_helper.dart';
import 'package:shopping/shared/services/permission_handler.dart';
import 'package:shopping/shared/services/secure_storage_helper.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_implementation.dart';
import 'package:shopping/user/core/app_cubit/data/repository_implementation/like_and_dislike_repository_implementation.dart';
import 'package:shopping/user/core/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/core/app_cubit/network/unlike_helper.dart';
import 'package:shopping/user/core/app_cubit/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/app_states.dart';
import 'package:shopping/user/core/methods/get_user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/methods/get_user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/create_account_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/create_account_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/create_account/data/repository_implementation/create_account_repo_implementation.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/network/create_account_helper.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/data_source/set_pin_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/data_source/set_pin_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/repository_implementation/set_pin_repo_implementation.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/repository_abstraction/set_pin_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/use_cases/set_pin_use_case.dart';
import 'package:shopping/user/features/authentication/payment_pin/network/set_pin_helper.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_cubit.dart';
import 'package:shopping/user/features/authentication/register/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/remind_me/controller/remind_me_cubit.dart';
import 'package:shopping/user/features/authentication/reset_password/controller/reset_password_cubit.dart';
import 'package:shopping/user/features/brand_items/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brands/data/data_source/brands_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/brands/data/data_source/brands_remote_data_source_implementation.dart';
import 'package:shopping/user/features/brands/data/repository_implementation/brands_repository_implementation.dart';
import 'package:shopping/user/features/brands/domain/repository_abstraction/brands_repository_abstraction.dart';
import 'package:shopping/user/features/brands/domain/use_cases/get_brands_use_case.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_cubit.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_implementation.dart';
import 'package:shopping/user/features/cart/data/repository_implementation/cart_repository_implementation.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';
import 'package:shopping/user/features/cart/domain/use_cases/get_cart_items_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/remove_item_from_cart_use_case.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_cubit.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_implementation.dart';
import 'package:shopping/user/features/edit_profile/data/repository_implementation/edit_profile_repository_implementation.dart';
import 'package:shopping/user/features/edit_profile/domain/repository_abstraction/edit_profile_repository_abstraction.dart';
import 'package:shopping/user/features/edit_profile/domain/use_case/submit_edit_use_case.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_implementation.dart';
import 'package:shopping/user/features/favorite/data/repository_implementation/favorite_repository_implementation.dart';
import 'package:shopping/user/features/favorite/domain/repository_abstraction/favorite_repository_abstraction.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/delete_fake_like_use_case.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/get_offer_use_case.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/get_product_use_case.dart';
import 'package:shopping/user/features/favorite/network/favourite_helper.dart';
import 'package:shopping/user/features/favorite/presentation/controller/favorite_cubit.dart';
import 'package:shopping/user/features/home/data/data_source/home_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/home/data/data_source/home_remote_data_source_implementation.dart';
import 'package:shopping/user/features/home/data/repository_implementation/home_repository_implementation.dart';
import 'package:shopping/user/features/home/domain/repository_abstraction/home_repository_abstraction.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_banners_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_partitions_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_top_rated_use_case.dart';
import 'package:shopping/user/features/home/network/home_helper.dart';
import 'package:shopping/user/features/home/presentation/controller/home_cubit.dart';
import 'package:shopping/user/features/home_layout/controller/home_layout_cubit.dart';
import 'package:shopping/user/features/splash/controller/splash_cubit.dart';

import '../shared/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  /// Features

  /// AUTHENTICATION METHODS

  /// 1- Email Check And Send Verification

  sl.registerFactory<CheckMailCubit>(
    () => CheckMailCubit(
      sendEmailVerificationUseCase: sl<SendEmailVerificationUseCase>(),
    ),
  );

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

  sl.registerFactory<CheckPhoneCubit>(
    () => CheckPhoneCubit(
      sendWhatsappVerificationUseCase: sl<SendPhoneVerificationUseCase>(),
    ),
  );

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

  /// 5- Deletes

  sl.registerLazySingleton<DeleteAuthAccountUseCase>(
    () =>
        DeleteAuthAccountUseCase(repoAbstraction: sl<DeletesRepoAbstraction>()),
  );

  sl.registerLazySingleton<DeleteImageUseCase>(
    () => DeleteImageUseCase(repoAbstraction: sl<DeletesRepoAbstraction>()),
  );

  sl.registerLazySingleton<DeleteDocumentUseCase>(
    () => DeleteDocumentUseCase(repoAbstraction: sl<DeletesRepoAbstraction>()),
  );

  sl.registerLazySingleton<DeletesRepoAbstraction>(
    () => DeletesRepoImplementation(
      remoteDataSourceAbstraction: sl<DeletesRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<DeletesRemoteDataSourceAbstraction>(
    () => DeletesRemoteDataSourceImplementation(
      deletesHelper: sl<DeletesHelper>(),
    ),
  );

  sl.registerLazySingleton<DeletesHelper>(() => DeletesHelper(dio: sl<Dio>()));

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

  /// 0- App cubit

  // Bloc
  sl.registerLazySingleton<AppCubit>(() {
    bool? initialIsDarkTheme;
    final Either<Failure, dynamic> result = sl<CacheHelper>().getData(
      key: sl<CacheHelper>().isDarkKey,
    );

    result.fold(
      (_) {
        initialIsDarkTheme = false;
      },
      (isDarkBoolValue) {
        initialIsDarkTheme = isDarkBoolValue;
      },
    );

    final bool initialIsPhoneWidth = 1.sw < 528;
    return AppCubit(
      likeUseCase: sl<LikeUseCase>(),
      unlikeUseCase: sl<UnlikeUseCase>(),
      initialIsDarkTheme: initialIsDarkTheme!,
      initialIsPhoneWidth: initialIsPhoneWidth,
    );
  });

  // UseCases
  sl.registerLazySingleton<LikeUseCase>(
    () => LikeUseCase(
      repositoryAbstraction: sl<LikeAndDislikeRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<UnlikeUseCase>(
    () => UnlikeUseCase(
      repositoryAbstraction: sl<LikeAndDislikeRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<LikeAndDislikeRepositoryAbstraction>(
    () => LikeAndDislikeRepositoryImplementation(
      likeAndDislikeRemoteDataSourceAbstraction:
          sl<LikeAndDislikeRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<LikeAndDislikeRemoteDataSourceAbstraction>(
    () => LikeAndDislikeRemoteDataSourceImplementation(
      likeHelper: sl<LikeHelper>(),
      unlikeHelper: sl<UnlikeHelper>(),
    ),
  );

  sl.registerLazySingleton<LikeHelper>(() => LikeHelper(dio: sl<Dio>()));
  sl.registerLazySingleton<UnlikeHelper>(() => UnlikeHelper(dio: sl<Dio>()));

  sl.registerFactory<SelectProductCubit>(
    () => SelectProductCubit(
      addProductToCartUseCase: sl<AddProductToCartUseCase>(),
      checkCartProductExistenceUseCase: sl<CheckCartProductExistenceUseCase>(),
      checkProductExistenceUseCase: sl<CheckProductExistenceUseCase>(),
      increaseCartProductQuantityUseCase:
          sl<IncreaseCartProductQuantityUseCase>(),
    ),
  );

  sl.registerFactory<SelectOfferCubit>(
    () => SelectOfferCubit(
      addOfferToCartUseCase: sl<AddOfferToCartUseCase>(),
      checkCartOfferExistenceUseCase: sl<CheckCartOfferExistenceUseCase>(),
      checkOfferExistenceUseCase: sl<CheckOfferExistenceUseCase>(),
      increaseCartOfferQuantityUseCase: sl<IncreaseCartOfferQuantityUseCase>(),
      checkProductExistenceUseCase: sl<CheckProductExistenceUseCase>(),
    ),
  );

  sl.registerLazySingleton<AddOfferToCartUseCase>(
    () => AddOfferToCartUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<AddProductToCartUseCase>(
    () => AddProductToCartUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<CheckCartOfferExistenceUseCase>(
    () => CheckCartOfferExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<CheckCartProductExistenceUseCase>(
    () => CheckCartProductExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<CheckOfferExistenceUseCase>(
    () => CheckOfferExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<CheckProductExistenceUseCase>(
    () => CheckProductExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<IncreaseCartOfferQuantityUseCase>(
    () => IncreaseCartOfferQuantityUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<IncreaseCartProductQuantityUseCase>(
    () => IncreaseCartProductQuantityUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<AddToCartHelper>(
    () => AddToCartHelper(dio: sl<Dio>()),
  );

  // 1- Splash
  sl.registerFactory<SplashCubit>(
    () => SplashCubit(
      refreshTokenUseCase: sl<RefreshTokenUseCase>(),
      getUserUseCase: sl<GetUserUseCase>(),
      getLikesUseCase: sl<GetLikesUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetUserUseCase>(
    () =>
        GetUserUseCase(repoAbstraction: sl<GetUserDataRepositoryAbstraction>()),
  );
  sl.registerLazySingleton<GetLikesUseCase>(
    () => GetLikesUseCase(
      repoAbstraction: sl<GetUserDataRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<GetUserDataRepositoryAbstraction>(
    () => GetUserDataRepositoryImplementation(
      remoteDataSourceAbstraction: sl<GetUserDataRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<GetUserDataRemoteDataSourceAbstraction>(
    () => GetUserDataRemoteDataSourceImplementation(
      getUserDataHelper: sl<GetUserDataHelper>(),
    ),
  );

  sl.registerLazySingleton<GetUserDataHelper>(
    () => GetUserDataHelper(dio: sl<Dio>()),
  );

  // 2- register cubit

  sl.registerFactory<RegisterCubit>(
    () => RegisterCubit(
      deleteAuthAccountUseCase: sl<DeleteAuthAccountUseCase>(),
      deleteImageUseCase: sl<DeleteImageUseCase>(),
      loginWithEmailAndPasswordUseCase: sl<LoginWithEmailAndPasswordUseCase>(),
      getUserUseCase: sl<GetUserUseCase>(),
      getLikesUseCase: sl<GetLikesUseCase>(),
    ),
  );

  sl.registerFactory<CreateAccountCubit>(
    () => CreateAccountCubit(createAccountUseCase: sl<CreateAccountUseCase>()),
  );

  // UseCases
  sl.registerLazySingleton<CreateAccountUseCase>(
    () => CreateAccountUseCase(
      repoAbstraction: sl<CreateAccountRepoAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<CreateAccountRepoAbstraction>(
    () => CreateAccountRepoImplementation(
      remoteDataSourceAbstraction:
          sl<CreateAccountRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<CreateAccountRemoteDataSourceAbstraction>(
    () => CreateAccountRemoteDataSourceImplementation(
      createAccountHelper: sl<CreateAccountHelper>(),
    ),
  );

  sl.registerLazySingleton<CreateAccountHelper>(
    () => CreateAccountHelper(dio: sl<Dio>()),
  );

  // 3- Forget password

  sl.registerFactory<ForgetPasswordCubit>(() => ForgetPasswordCubit());

  // 4- Payment pin

  sl.registerFactory<PaymentPinCubit>(
    () => PaymentPinCubit(setPinUseCase: sl<SetPinUseCase>()),
  );

  // UseCases
  sl.registerLazySingleton<SetPinUseCase>(
    () => SetPinUseCase(repoAbstraction: sl<SetPinRepoAbstraction>()),
  );

  // Repository
  sl.registerLazySingleton<SetPinRepoAbstraction>(
    () => SetPinRepoImplementation(
      remoteDataSourceAbstraction: sl<SetPinRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<SetPinRemoteDataSourceAbstraction>(
    () =>
        SetPinRemoteDataSourceImplementation(setPinHelper: sl<SetPinHelper>()),
  );

  sl.registerLazySingleton<SetPinHelper>(() => SetPinHelper(dio: sl<Dio>()));

  // 5- remind me

  sl.registerFactory<RemindMeCubit>(
    () => RemindMeCubit(
      refreshTokenUseCase: sl<RefreshTokenUseCase>(),
      getUserUseCase: sl<GetUserUseCase>(),
      getLikesUseCase: sl<GetLikesUseCase>(),
    ),
  );

  // 6- reset password

  sl.registerFactory<ResetPasswordCubit>(
    () => ResetPasswordCubit(
      sendResetPasswordEmailUseCase: sl<SendResetPasswordEmailUseCase>(),
    ),
  );

  sl.registerFactory<BrandItemsCubit>(
    () => BrandItemsCubit(
      getCategoriesUseCase: sl<GetCategoriesUseCase>(),
      getCategoryProductsUseCase: sl<GetCategoryProductsUseCase>(),
      loadMoreCategoryProductsUseCase: sl<LoadMoreCategoryProductsUseCase>(),
      getBrandOffersUseCase: sl<GetBrandOffersUseCase>(),
      loadMoreBrandOffersUseCase: sl<LoadMoreBrandOffersUseCase>(),
      getSearchedProductsAndOffersUseCase:
          sl<GetSearchedProductsAndOffersUseCase>(),
    ),
  );

  sl.registerFactory<BrandsCubit>(
    () => BrandsCubit(getBrandsUseCase: sl<GetBrandsUseCase>()),
  );

  // UseCases
  sl.registerLazySingleton<GetBrandsUseCase>(
    () => GetBrandsUseCase(
      repositoryAbstraction: sl<BrandsRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<BrandsRepositoryAbstraction>(
    () => BrandsRepositoryImplementation(
      brandsRemoteDataSourceAbstraction:
          sl<BrandsRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<BrandsRemoteDataSourceAbstraction>(
    () => BrandsRemoteDataSourceImplementation(
      getBrandsHelper: sl<GetBrandsHelper>(),
    ),
  );

  sl.registerLazySingleton<GetBrandsHelper>(
    () => GetBrandsHelper(dio: sl<Dio>()),
  );

  sl.registerFactory<CartCubit>(
    () => CartCubit(
      getCartItemsUseCase: sl<GetCartItemsUseCase>(),
      removeItemFromCartUseCase: sl<RemoveItemFromCartUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetCartItemsUseCase>(
    () => GetCartItemsUseCase(
      repositoryAbstraction: sl<CartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<RemoveItemFromCartUseCase>(
    () => RemoveItemFromCartUseCase(
      repositoryAbstraction: sl<CartRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<CartRepositoryAbstraction>(
    () => CartRepositoryImplementation(
      remoteDataSourceAbstraction: sl<CartRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<CartRemoteDataSourceAbstraction>(
    () => CartRemoteDataSourceImplementation(cartHelper: sl<CartHelper>()),
  );

  sl.registerLazySingleton<CartHelper>(() => CartHelper(dio: sl<Dio>()));

  sl.registerFactory<EditProfileCubit>(
    () => EditProfileCubit(submitEditUseCase: sl<SubmitEditUseCase>()),
  );

  // UseCases
  sl.registerLazySingleton<SubmitEditUseCase>(
    () => SubmitEditUseCase(
      repositoryAbstraction: sl<EditProfileRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<EditProfileRepositoryAbstraction>(
    () => EditProfileRepositoryImplementation(
      editProfileRemoteDataSourceAbstraction:
          sl<EditProfileRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<EditProfileRemoteDataSourceAbstraction>(
    () => EditProfileRemoteDataSourceImplementation(
      submitEditHelper: sl<SubmitEditHelper>(),
    ),
  );

  sl.registerLazySingleton<SubmitEditHelper>(
    () => SubmitEditHelper(dio: sl<Dio>()),
  );

  sl.registerFactory<FavoriteCubit>(
    () => FavoriteCubit(
      getProductUseCase: sl<GetProductUseCase>(),
      getOfferUseCase: sl<GetOfferUseCase>(),
      deleteFakeLikeUseCase: sl<DeleteFakeLikeUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetProductUseCase>(
    () => GetProductUseCase(
      repositoryAbstraction: sl<FavoriteRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetOfferUseCase>(
    () => GetOfferUseCase(
      repositoryAbstraction: sl<FavoriteRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<DeleteFakeLikeUseCase>(
    () => DeleteFakeLikeUseCase(
      repositoryAbstraction: sl<FavoriteRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<FavoriteRepositoryAbstraction>(
    () => FavoriteRepositoryImplementation(
      remoteDataSourceAbstraction: sl<FavoriteRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<FavoriteRemoteDataSourceAbstraction>(
    () => FavoriteRemoteDataSourceImplementation(
      favouriteHelper: sl<FavouriteHelper>(),
    ),
  );

  sl.registerLazySingleton<FavouriteHelper>(
    () => FavouriteHelper(dio: sl<Dio>()),
  );

  // Helpers
  sl.registerLazySingleton<PermissionHandlerService>(
    () => PermissionHandlerService(),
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

  sl.registerFactory<HomeCubit>(
    () => HomeCubit(
      getBannersUseCase: sl<GetBannersUseCase>(),
      getPartitionsUseCase: sl<GetPartitionsUseCase>(),
      getTopRatedUseCase: sl<GetTopRatedUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetBannersUseCase>(
    () => GetBannersUseCase(
      repositoryAbstraction: sl<HomeRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetPartitionsUseCase>(
    () => GetPartitionsUseCase(
      repositoryAbstraction: sl<HomeRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetTopRatedUseCase>(
    () => GetTopRatedUseCase(
      repositoryAbstraction: sl<HomeRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<HomeRepositoryAbstraction>(
    () => HomeRepositoryImplementation(
      homeRemoteDataSourceAbstraction: sl<HomeRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<HomeRemoteDataSourceAbstraction>(
    () => HomeRemoteDataSourceImplementation(homeHelper: sl<HomeHelper>()),
  );

  sl.registerLazySingleton<HomeHelper>(() => HomeHelper(dio: sl<Dio>()));

  sl.registerFactory<HomeLayoutCubit>(
    () => HomeLayoutCubit(
      refreshTokenUseCase: sl<RefreshTokenUseCase>(),
      getUserUseCase: sl<GetUserUseCase>(),
      getLikesUseCase: sl<GetLikesUseCase>(),
      setUserLocationUseCase: sl<SetUserLocationUseCase>(),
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
  sl.registerFactory<PhoneFormFieldWithVerificationButtonCubit>(
    () => PhoneFormFieldWithVerificationButtonCubit(
      phoneFormFieldCubit: sl<PhoneFormFieldCubit>(),
    ),
  );

  sl.registerFactory<EmailFormFieldWithVerificationButtonCubit>(
        () => EmailFormFieldWithVerificationButtonCubit(
      emailFormFieldCubit: sl<ConditionalEmailFormFieldCubit>(),
    ),
  );

  sl.registerFactory<NameFormFieldCubit>(() => NameFormFieldCubit());
  sl.registerFactory<ConditionalNameFormFieldCubit>(
    () => ConditionalNameFormFieldCubit(),
  );
  sl.registerFactory<LocationFormFieldCubit>(() => LocationFormFieldCubit());
}
