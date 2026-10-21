import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/controller/app_states.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/check_and_get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/features/item/data/data_source/add_to_cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/data/data_source/add_to_cart_remote_data_source_implementation.dart';
import 'package:shopping/user/core/features/item/data/repository_implementation/add_to_cart_repository_implementation.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/images_builder/controller/images_builder_cubit.dart';
import 'package:shopping/user/core/features/search_products/presentation/controller/search_products_cubit.dart';
import 'package:shopping/user/core/features/user_data/data/repository_implementation/get_user_data_repository_implementation.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/register/data/repository_implementation/login_with_email_and_password_repo_implementation.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_without_document_use_case.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import 'package:shopping/user/core/services/remote/content_type_interceptor.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio_pretty_logger.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/get_category_use_case.dart';
import 'package:shopping/user/features/brand_items/domain/use_cases/load_more_category_products_use_case.dart';
import 'package:shopping/user/core/features/search_products/data/data_source/get_searched_products_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/search_products/data/data_source/get_searched_products_remote_data_source_implementation.dart';
import 'package:shopping/user/core/features/search_products/data/repository_implementation/get_searched_products_repo_implementation.dart';
import 'package:shopping/user/core/features/search_products/domain/repository_abstraction/get_searched_products_repo_abstraction.dart';
import 'package:shopping/user/core/features/search_products/domain/use_case/get_searched_products_use_case.dart';
import 'package:shopping/user/core/services/remote/expired_token_interceptor.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/add_product_to_cart_use_case.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/check_cart_product_existence_use_case.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/check_product_existence_use_case.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/increase_cart_product_quantity_use_case.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_cubit.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/get_images_helper.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_implementation.dart';
import 'package:shopping/user/core/app_cubit/data/repository_implementation/like_and_dislike_repository_implementation.dart';
import 'package:shopping/user/core/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/create_account_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/create_account_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/create_account/data/repository_implementation/create_account_repo_implementation.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/data_source/set_pin_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/data_source/set_pin_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/repository_implementation/set_pin_repo_implementation.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/repository_abstraction/set_pin_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/use_cases/set_pin_use_case.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/remind_me/controller/remind_me_cubit.dart';
import 'package:shopping/user/features/authentication/reset_password/controller/reset_password_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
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
import 'package:shopping/user/features/cart/domain/use_cases/get_cart_products_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/remove_item_from_cart_use_case.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_cubit.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source_abstraction.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source_implementation.dart';
import 'package:shopping/user/features/conversations/data/local/chat_database.dart';
import 'package:shopping/user/features/conversations/data/repository_implementation/pending_messages_repository_implementation.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/pending_messages_repository_abstraction.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_conversations_use_case.dart';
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
import 'package:shopping/user/features/favorite/presentation/controller/favorite_cubit.dart';
import 'package:shopping/user/features/home/data/data_source/home_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/home/data/data_source/home_remote_data_source_implementation.dart';
import 'package:shopping/user/features/home/data/repository_implementation/home_repository_implementation.dart';
import 'package:shopping/user/features/home/domain/repository_abstraction/home_repository_abstraction.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_banners_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_partitions_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_top_rated_use_case.dart';
import 'package:shopping/user/features/home/presentation/controller/home_cubit.dart';
import 'package:shopping/user/features/home_layout/controller/home_layout_cubit.dart';
import 'package:shopping/user/features/authentication/splash/controller/splash_cubit.dart';

import 'core/features/refresh_token/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'core/features/refresh_token/data/data_source/refresh_token_remote_data_source_implementation.dart';
import 'core/features/refresh_token/data/repository_implementation/check_and_get_user_data_repository_implementation.dart';
import 'core/features/user_data/data/data_source/get_user_data_remote_data_source_abstraction.dart';
import 'core/features/user_data/data/data_source/get_user_data_remote_data_source_implementation.dart';
import 'features/authentication/check_email_and_send_verification/data/data_source/email_check_and_send_verification_remote_data_source_abstraction.dart';
import 'features/authentication/check_email_and_send_verification/data/data_source/email_check_and_send_verification_remote_data_source_implementation.dart';
import 'features/authentication/check_email_and_send_verification/data/repository_implementation/email_check_and_send_verification_repository_implementation.dart';
import 'features/authentication/check_email_and_send_verification/domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';
import 'features/authentication/check_email_and_send_verification/domain/use_cases/check_email_existence_use_case.dart';
import 'features/authentication/check_email_and_send_verification/domain/use_cases/send_email_verification_use_case.dart';
import 'features/authentication/check_email_and_send_verification/domain/use_cases/send_reset_password_email_use_case.dart';
import 'features/authentication/check_email_and_send_verification/presentation/check_email/controller/check_email_cubit.dart';
import 'core/features/user_data/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import 'core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import 'core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'features/conversations/domain/entities/chat_parameters.dart';
import 'features/conversations/domain/use_cases/listen_messages_use_case.dart';
import 'features/conversations/domain/use_cases/get_older_conversations_use_case.dart';
import 'features/conversations/domain/use_cases/get_older_massages_use_case.dart';
import 'features/conversations/domain/use_cases/send_message_use_case.dart';
import 'features/conversations/domain/use_cases/update_message_receipt_use_case.dart';
import 'features/conversations/domain/use_cases/get_conversation_summary_use_case.dart';
import 'features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'features/conversations/domain/use_cases/listen_presence_use_case.dart';
import 'features/conversations/domain/use_cases/set_typing_use_case.dart';
import 'features/conversations/domain/use_cases/update_presence_use_case.dart';
import 'features/conversations/domain/use_cases/get_pending_messages_use_case.dart';
import 'features/conversations/domain/use_cases/save_pending_message_use_case.dart';
import 'features/conversations/domain/use_cases/mark_pending_message_failed_use_case.dart';
import 'features/conversations/domain/use_cases/delete_pending_message_use_case.dart';
import 'features/conversations/presentation/controller/chat_cubit.dart';
import 'features/google_maps/data/data_source/google_maps_remote_data_source_abstraction.dart';
import 'features/google_maps/data/data_source/google_maps_remote_data_source_implementation.dart';
import 'features/google_maps/data/repository_implementation/google_maps_repo_implementation.dart';
import 'features/google_maps/domain/repository_abstraction/google_maps_repo_abstraction.dart';
import 'features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import 'features/google_maps/domain/use_cases/get_searched_places_use_case.dart';
import 'features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import 'features/google_maps/domain/use_cases/set_user_location_use_case.dart';
import 'core/services/local/location_helper.dart';
import 'features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'features/check_phone_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_abstraction.dart';
import 'features/check_phone_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_implementation.dart';
import 'features/check_phone_and_send_verification/data/repository_implementation/phone_check_and_send_verification_repository_implementation.dart';
import 'features/check_phone_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'features/check_phone_and_send_verification/domain/use_cases/check_phone_existence_use_case.dart';
import 'features/check_phone_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';
import 'features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import 'core/text_form_fields/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'features/brand_items/data/data_source/brand_items_remote_data_source_abstraction.dart';
import 'features/brand_items/data/data_source/brand_items_remote_data_source_implementation.dart';
import 'features/brand_items/data/repository_implementation/brand_items_repository_implementation.dart';
import 'features/brand_items/domain/use_cases/get_category_products_use_case.dart';
import 'features/conversations/data/data_source/conversations_remote_data_source_implementation.dart';
import 'features/conversations/data/repository_implementation/conversations_repository_implementation.dart';
import 'features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';
import 'features/conversations/presentation/controller/conversations_cubit.dart';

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
      dioHelper: sl<DioHelper>(),
    ),
  );

  /// 2-Login With Email And Password

  sl.registerLazySingleton<LoginWithEmailAndPasswordUseCase>(
    () => LoginWithEmailAndPasswordUseCase(
      repoAbstraction: sl<LoginWithEmailAndPasswordRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<LoginWithoutDocumentUseCase>(
    () => LoginWithoutDocumentUseCase(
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
      dioHelper: sl<DioHelper>(),
    ),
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
      dioHelper: sl<DioHelper>(),
    ),
  );

  /// BRAND METHODS

  sl.registerLazySingleton<GetCategoryUseCase>(
    () => GetCategoryUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<LoadMoreCategoryProductsUseCase>(
    () => LoadMoreCategoryProductsUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<BrandItemsRepositoryAbstraction>(
    () => BrandItemsRepositoryImplementation(
      brandItemsRemoteDataSourceAbstraction:
          sl<BrandItemsRemoteDataSourceAbstraction>(),
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  sl.registerLazySingleton<BrandItemsRemoteDataSourceAbstraction>(
    () => BrandItemsRemoteDataSourceImplementation(
      dioHelper: sl<DioHelper>(),
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  /// GET SEARCHED PRODUCTS

  // cubit
  sl.registerFactory<SearchProductsCubit>(
    () => SearchProductsCubit(
      getSearchedProductsUseCase: sl<GetSearchedProductsUseCase>(),
    ),
  );

  sl.registerLazySingleton<GetSearchedProductsUseCase>(
    () => GetSearchedProductsUseCase(
      repositoryAbstraction: sl<GetSearchedProductsRepoAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetSearchedProductsRepoAbstraction>(
    () => GetSearchedProductsRepoImplementation(
      remoteDataSourceAbstraction:
          sl<GetSearchedProductsRemoteDataSourceAbstraction>(),
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  sl.registerLazySingleton<GetSearchedProductsRemoteDataSourceAbstraction>(
    () => GetSearchedProductsRemoteDataSourceImplementation(
      dioHelper: sl<DioHelper>(),
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  /// GOOGLE MAPS METHODS

  // Blocs
  sl.registerFactory<GoogleMapsCubit>(
    () => GoogleMapsCubit(
      getPlaceNameUseCase: sl<GetPlaceNameUseCase>(),
      getUserCurrentPositionUseCase: sl<GetUserCurrentPositionUseCase>(),
      updateUserLocationUseCase: sl<UpdateUserLocationUseCase>(),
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
  sl.registerLazySingleton<UpdateUserLocationUseCase>(
    () => UpdateUserLocationUseCase(
      repoAbstraction: sl<GoogleMapsRepoAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<GoogleMapsRepoAbstraction>(
    () => GoogleMapsRepoImplementation(
      remoteDataSourceAbstraction: sl<GoogleMapsRemoteDataSourceAbstraction>(),
      permissionHandler: sl<PermissionHandlerService>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<GoogleMapsRemoteDataSourceAbstraction>(
    () => GoogleMapsRemoteDataSourceImplementation(
      dioHelper: sl<DioHelper>(),
      locationHelper: sl<LocationHelper>(),
    ),
  );

  sl.registerLazySingleton<LocationHelper>(() => LocationHelper());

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
      updatePresenceUseCase: sl<UpdatePresenceUseCase>(),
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
      dioHelper: sl<DioHelper>(),
    ),
  );

  sl.registerFactory<SelectProductCubit>(
    () => SelectProductCubit(
      addProductToCartUseCase: sl<AddProductToCartUseCase>(),
      checkProductExistenceUseCase: sl<CheckProductExistenceUseCase>(),
      increaseCartProductQuantityUseCase:
          sl<IncreaseCartProductQuantityUseCase>(),
      checkCartProductExistenceUseCase: sl<CheckCartProductExistenceUseCase>(),
    ),
  );

  sl.registerFactory<ImagesBuilderCubit>(() => ImagesBuilderCubit());

  sl.registerLazySingleton<AddProductToCartUseCase>(
    () => AddProductToCartUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<CheckCartProductExistenceUseCase>(
    () => CheckCartProductExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<CheckProductExistenceUseCase>(
    () => CheckProductExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<IncreaseCartProductQuantityUseCase>(
    () => IncreaseCartProductQuantityUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<AddToCartRepositoryAbstraction>(
    () => AddToCartRepositoryImplementation(
      remoteDataSourceAbstraction: sl<AddToCartRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<AddToCartRemoteDataSourceAbstraction>(
    () => AddToCartRemoteDataSourceImplementation(dioHelper: sl<DioHelper>()),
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
  sl.registerLazySingleton<RefreshTokenUseCase>(
    () => RefreshTokenUseCase(
      repoAbstraction: sl<RefreshTokenDataRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<GetUserDataRepositoryAbstraction>(
    () => GetUserDataRepositoryImplementation(
      remoteDataSourceAbstraction: sl<GetUserDataRemoteDataSourceAbstraction>(),
    ),
  );
  sl.registerLazySingleton<RefreshTokenDataRepositoryAbstraction>(
    () => RefreshTokenDataRepositoryImplementation(
      remoteDataSourceAbstraction:
          sl<RefreshTokenDataRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<GetUserDataRemoteDataSourceAbstraction>(
    () => GetUserDataRemoteDataSourceImplementation(dioHelper: sl<DioHelper>()),
  );
  sl.registerLazySingleton<RefreshTokenDataRemoteDataSourceAbstraction>(
    () => RefreshTokenDataRemoteDataSourceImplementation(
      dioHelper: sl<DioHelper>(),
    ),
  );

  // 2- register cubit

  sl.registerFactory<RegisterCubit>(
    () => RegisterCubit(
      loginWithEmailAndPasswordUseCase: sl<LoginWithEmailAndPasswordUseCase>(),
      getUserUseCase: sl<GetUserUseCase>(),
      getLikesUseCase: sl<GetLikesUseCase>(),
      loginWithoutDocumentUseCase: sl<LoginWithoutDocumentUseCase>(),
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
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<CreateAccountRemoteDataSourceAbstraction>(
    () => CreateAccountRemoteDataSourceImplementation(
      dioHelper: sl<DioHelper>(),
      sharedRepo: sl<SharedRepositoryImplementationMethods>(),
    ),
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
    () => SetPinRemoteDataSourceImplementation(dioHelper: sl<DioHelper>()),
  );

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
      getCategoryProductsUseCase: sl<GetCategoryProductsUseCase>(),
      getCategoryUseCase: sl<GetCategoryUseCase>(),
      loadMoreCategoryProductsUseCase: sl<LoadMoreCategoryProductsUseCase>(),
    ),
  );

  sl.registerFactory<BrandsCubit>(
    () => BrandsCubit(getBrandsUseCase: sl<GetBrandsUseCase>()),
  );

  // UseCases

  sl.registerLazySingleton<GetCategoryProductsUseCase>(
    () => GetCategoryProductsUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );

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
    () => BrandsRemoteDataSourceImplementation(dioHelper: sl<DioHelper>()),
  );

  sl.registerFactory<CartCubit>(
    () => CartCubit(
      getCartProductsUseCase: sl<GetCartProductsUseCase>(),
      removeItemFromCartUseCase: sl<RemoveItemFromCartUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetCartProductsUseCase>(
    () => GetCartProductsUseCase(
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
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<CartRemoteDataSourceAbstraction>(
    () => CartRemoteDataSourceImplementation(
      dioHelper: sl<DioHelper>(),
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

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
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<EditProfileRemoteDataSourceAbstraction>(
    () => EditProfileRemoteDataSourceImplementation(dioHelper: sl<DioHelper>()),
  );

  sl.registerFactory<FavoriteCubit>(
    () => FavoriteCubit(
      deleteFakeLikeUseCase: sl<DeleteFakeLikeUseCase>(),
      sharedMethods: sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  // UseCases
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
    () => FavoriteRemoteDataSourceImplementation(dioHelper: sl<DioHelper>()),
  );

  // Helpers
  sl.registerLazySingleton<PermissionHandlerService>(
    () => PermissionHandlerService(),
  );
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
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<HomeRemoteDataSourceAbstraction>(
    () => HomeRemoteDataSourceImplementation(
      dioHelper: sl<DioHelper>(),
      sharedRepositoryImplementationMethods:
          sl<SharedRepositoryImplementationMethods>(),
    ),
  );

  sl.registerFactory<HomeLayoutCubit>(
    () => HomeLayoutCubit(
      refreshTokenUseCase: sl<RefreshTokenUseCase>(),
      getUserUseCase: sl<GetUserUseCase>(),
      getLikesUseCase: sl<GetLikesUseCase>(),
    ),
  );

  /// Chat & Conversations

  sl.registerFactory<ConversationsCubit>(
    () => ConversationsCubit(
      listenConversationsUseCase: sl<ListenConversationsUseCase>(),
      getOlderConversationsUseCase: sl<GetOlderConversationsUseCase>(),
      getUserUseCase: sl<GetUserUseCase>(),
    ),
  );

  sl.registerFactoryParam<ChatCubit, ChatParameters, void>(
    (params, _) => ChatCubit(
      conversationId: params.conversationId,
      otherUserId: params.otherUserId,
      otherUserName: params.otherUserName,
      otherUserImage: params.otherUserImage,
      getConversationSummaryUseCase: sl<GetConversationSummaryUseCase>(),
      listenMessagesUseCase: sl<ListenMessagesUseCase>(),
      listenTypingUseCase: sl<ListenTypingUseCase>(),
      listenPresenceUseCase: sl<ListenPresenceUseCase>(),
      setTypingUseCase: sl<SetTypingUseCase>(),
      getOlderMessagesUseCase: sl<GetOlderMessagesUseCase>(),
      sendMessageUseCase: sl<SendMessageUseCase>(),
      updateMessageReceiptUseCase: sl<UpdateMessageReceiptUseCase>(),
      getPendingMessagesUseCase: sl<GetPendingMessagesUseCase>(),
      savePendingMessageUseCase: sl<SavePendingMessageUseCase>(),
      markPendingMessageFailedUseCase: sl<MarkPendingMessageFailedUseCase>(),
      deletePendingMessageUseCase: sl<DeletePendingMessageUseCase>(),
    ),
  );

  sl.registerLazySingleton<ListenConversationsUseCase>(
    () => ListenConversationsUseCase(
      repositoryAbstraction: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<ListenMessagesUseCase>(
    () => ListenMessagesUseCase(
      repositoryAbstraction: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<ListenTypingUseCase>(
    () => ListenTypingUseCase(
      repository: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<ListenPresenceUseCase>(
    () => ListenPresenceUseCase(
      repository: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SetTypingUseCase>(
    () =>
        SetTypingUseCase(repository: sl<ConversationsRepositoryAbstraction>()),
  );

  sl.registerLazySingleton<UpdatePresenceUseCase>(
    () => UpdatePresenceUseCase(
      repository: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetOlderConversationsUseCase>(
    () => GetOlderConversationsUseCase(
      repositoryAbstraction: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetOlderMessagesUseCase>(
    () => GetOlderMessagesUseCase(
      repositoryAbstraction: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<SendMessageUseCase>(
    () => SendMessageUseCase(
      repositoryAbstraction: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<UpdateMessageReceiptUseCase>(
    () => UpdateMessageReceiptUseCase(
      repository: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<GetPendingMessagesUseCase>(
    () => GetPendingMessagesUseCase(
      repository: sl<PendingMessagesRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<SavePendingMessageUseCase>(
    () => SavePendingMessageUseCase(
      repository: sl<PendingMessagesRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<MarkPendingMessageFailedUseCase>(
    () => MarkPendingMessageFailedUseCase(
      repository: sl<PendingMessagesRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<DeletePendingMessageUseCase>(
    () => DeletePendingMessageUseCase(
      repository: sl<PendingMessagesRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<PendingMessagesRepositoryAbstraction>(
    () => PendingMessagesRepositoryImplementation(
      localDataSource: sl<PendingMessagesLocalDataSourceAbstraction>(),
    ),
  );
  sl.registerLazySingleton<PendingMessagesLocalDataSourceAbstraction>(
    () => PendingMessagesLocalDataSourceImplementation(
      chatDatabase: sl<ChatDatabase>(),
    ),
  );
  sl.registerLazySingleton<ChatDatabase>(() => ChatDatabase());

  sl.registerLazySingleton<GetConversationSummaryUseCase>(
    () => GetConversationSummaryUseCase(
      repository: sl<ConversationsRepositoryAbstraction>(),
    ),
  );

  sl.registerLazySingleton<ConversationsRepositoryAbstraction>(
    () => ConversationsRepositoryImplementation(
      remoteDataSource: sl<ConversationsRemoteDataSourceAbstraction>(),
    ),
  );

  sl.registerLazySingleton<ConversationsRemoteDataSourceAbstraction>(
    () =>
        ConversationsRemoteDataSourceImplementation(dioHelper: sl<DioHelper>()),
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
    dio.interceptors.addAll([
      DioPrettyLogger.interceptor,
      ContentTypeInterceptor(),
      ExpiredTokenInterceptor(dio, () async {
        sl<AppCubit>().emit(
          TokenFailedState(previousState: sl<AppCubit>().state),
        );
        sl<SecureStorageHelper>().removeData(
          key: sl<SecureStorageHelper>().refreshTokenEndPoint,
        );
      }, sl<SecureStorageHelper>()),
    ]);
    return dio;
  });
  sl.registerLazySingleton<DioHelper>(() => DioHelper(dio: sl<Dio>()));
  sl.registerLazySingleton<FirebaseSharedHelper>(
    () => FirebaseSharedHelper(dioHelper: sl<DioHelper>()),
  );
  sl.registerLazySingleton<SharedRepositoryImplementationMethods>(
    () => SharedRepositoryImplementationMethods(
      firebaseSharedHelper: sl<FirebaseSharedHelper>(),
    ),
  );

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
