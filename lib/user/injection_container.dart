import 'package:dartz/dartz.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_reset_password_email/network/send_reset_password_email_helper.dart';
import 'package:shopping/shared/network_services/get_cart_items_helper.dart';
import 'package:shopping/shared/network_services/increase_cart_product_quantity_helper.dart';
import 'package:shopping/shared/network_services/remove_from_cart_helper.dart';
import 'package:shopping/shared/text_form_fields/conditional_email/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/user/core/app_cubit/presentation/controller/app_cubit.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_email_existence/network/check_email_existence_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/create_account/network/create_account_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_auth_account/network/delete_fake_auth_account_helper.dart';
import 'package:shopping/shared/network_services/delete_fake_like_helper.dart';
import 'package:shopping/shared/services/location_services/location_helper.dart';
import 'package:shopping/shared/network_services/get_brands_helper.dart';
import 'package:shopping/shared/network_services/set_user_location_helper.dart';
import 'package:shopping/shared/network_services/submit_edit_helper.dart';
import 'package:shopping/shared/network_services/get_partitions_helper.dart';
import 'package:shopping/shared/network_services/get_searched_places_helper.dart';
import 'package:shopping/shared/network_services/get_top_rated_helper.dart';
import 'package:shopping/shared/services/permission_handler.dart';
import 'package:shopping/shared/services/secure_storage_helper.dart';
import 'package:shopping/shared/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/phone/cubit/phone_form_field_cubit.dart';
import 'package:shopping/user/core/app_cubit/presentation/controller/app_states.dart';
import 'package:shopping/shared/features/authentication/data/authentication_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/app_cubit/presentation/select_item/data/data_source/select_item_remote_data_source_implementation.dart';
import 'package:shopping/user/core/app_cubit/presentation/select_item/data/repository_implementation/select_item_repository_implementation.dart';
import 'package:shopping/user/core/features/add_to_cart/data/add_to_cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/reposetory_abstraction/add_to_cart_repository_abstraction.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/add_offer_to_cart_use_case.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/use_cases/add_product_to_cart_use_case.dart';
import 'package:shopping/user/features/authentication/data/data_source/authentication_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/data/repository_implementation/authentication_repo_impl.dart';
import 'package:shopping/shared/features/authentication/domain/repository_abstraction/authentication_repo_abstraction.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/delete_fake_auth_account_use_case.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/delete_fake_image_use_case.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/send_email_verification_use_case.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/send_whatsapp_verification_use_case.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/set_pin_use_case.dart';
import 'package:shopping/user/features/authentication/presentation/check_email/controller/check_email_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/create_account/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/payment_pin/controller/payment_pin_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/register/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/remind_me/controller/remind_me_cubit.dart';
import 'package:shopping/user/features/brand_items/use_cases/get_brand_offers_use_case.dart';
import 'package:shopping/shared/features/brand_items/domain/use_ceses/get_categories_use_case.dart';
import 'package:shopping/shared/features/brand_items/domain/use_ceses/get_category_products_use_case.dart';
import 'package:shopping/shared/features/brand_items/domain/use_ceses/get_searched_products_and_offers_use_case.dart';
import 'package:shopping/user/features/brand_items/use_cases/load_more_brand_offers_use_case.dart';
import 'package:shopping/shared/features/brand_items/domain/use_ceses/load_more_category_products_use_case.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';
import 'package:shopping/user/features/cart/domain/use_cases/get_cart_items_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/remove_item_from_cart_use_case.dart';
import 'package:shopping/user/features/home_layout/data/repository_implementation/home_layout_repository_implementation.dart';
import 'package:shopping/user/features/splash/data/repository_implementation/splash_repository_implementation.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/refresh_token_use_case.dart';

import 'package:shopping/user/features/splash/presentation/controller/splash_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/features/authentication/presentation/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_cubit.dart';
import 'package:shopping/shared/features/google_maps/data/data_source/google_maps_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/google_maps/data/data_source/google_maps_remote_data_source_implement.dart';
import 'package:shopping/shared/features/google_maps/data/repo_impl/google_maps_repo_implement.dart';
import 'package:shopping/shared/features/google_maps/domain/repo_abstraction/google_maps_repo_abstraction.dart';
import 'package:shopping/shared/features/google_maps/domain/use_cases/set_user_location_use_case.dart';
import 'package:shopping/shared/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_implementation.dart';
import 'package:shopping/user/core/app_cubit/data/repository_implementation/like_and_dislike_repository_implementation.dart';
import 'package:shopping/user/core/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/brand_items/data/data_source/brand_items_remote_data_source_implementation.dart';
import 'package:shopping/user/features/brand_items/data/repository_implementation/brand_items_repository_implementation.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_implementation.dart';
import 'package:shopping/user/features/favorite/data/repository_implementation/favorite_repository_implementation.dart';
import 'package:shopping/user/features/favorite/domain/repository_abstraction/favorite_repository_abstraction.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/get_user_use_case.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/features/home_layout/data/data_source/home_layout_remote_data_source_implementation.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import '../shared/components/methods/authentication_methods/delete_fake_image/network/delete_fake_image_helper.dart';
import '../shared/components/methods/brand_methods/get_brand_offers/network/get_brand_offers_helper.dart';
import '../shared/components/methods/brand_methods/get_categories/network/get_categories_helper.dart';
import '../shared/components/methods/brand_methods/get_category_products/network/get_category_products_helper.dart';
import '../shared/components/methods/authentication_methods/get_likes/network/get_likes_helper.dart';
import '../shared/components/methods/get_offer/network/get_offer_helper.dart';
import '../shared/components/methods/get_product/network/get_product_helper.dart';
import '../shared/components/methods/get_searched_products_and_offers/network/get_searched_products_and_offers_helper.dart';
import '../shared/components/methods/authentication_methods/get_user_data/network/get_user_data_helper.dart';
import '../shared/components/methods/brand_methods/load_more_brand_offers/network/load_more_brand_offers_helper.dart';
import '../shared/components/methods/brand_methods/load_more_category_products/network/load_more_category_products_helper.dart';
import '../shared/components/methods/authentication_methods/login_with_email_and_password/network/login_helper.dart';
import '../shared/components/methods/authentication_methods/refresh_token/network/refresh_token_helper.dart';
import '../shared/components/methods/authentication_methods/send_email_verification/network/send_email_verification_helper.dart';
import '../shared/components/methods/authentication_methods/send_phone_verification/network/send_phone_verification_helper.dart';
import '../shared/components/methods/authentication_methods/set_pin/network/set_pin_helper.dart';
import '../shared/services/cache_helper.dart';
import '../shared/features/authentication/domain/use_cases/check_phone_existing_use_case.dart';
import '../shared/features/authentication/domain/use_cases/create_account_use_case.dart';
import '../shared/features/brand_items/data/brand_items_remote_data_source_abstraction.dart';
import '../shared/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';
import '../shared/features/get_item/data/get_item_remote_data_source_abstraction.dart';
import '../shared/features/get_item/domain/repository_abstraction/get_item_repository_abstraction.dart';
import '../shared/services/get_images_helper.dart';
import '../shared/network_services/add_offer_to_cart.dart';
import '../shared/network_services/add_product_to_cart.dart';
import '../shared/network_services/check_cart_offer_existence_helper.dart';
import '../shared/network_services/check_cart_product_existence_helper.dart';
import '../shared/network_services/check_offer_existence_helper.dart';
import '../shared/network_services/check_product_existence_helper.dart';
import '../shared/network_services/dio_inspector.dart';
import '../shared/network_services/get_banners_helper.dart';
import '../shared/network_services/increase_cart_offer_quantity_helper.dart';
import '../shared/text_form_fields/forget_password_email/cubit/forget_password_email_cubit.dart';
import 'package:shopping/shared/features/get_item/domain/use_cases/get_offer_use_case.dart';
import 'package:shopping/shared/features/get_item/domain/use_cases/get_product_use_case.dart';
import 'core/app_cubit/presentation/select_item/presentation/offer/controller/select_offer_cubit.dart';
import 'core/app_cubit/presentation/select_item/presentation/product/controller/select_product_cubit.dart';
import 'core/features/add_to_cart/domain/use_cases/check_cart_offer_existence_use_case.dart';
import 'core/features/add_to_cart/domain/use_cases/check_cart_product_existence_use_case.dart';
import 'core/features/add_to_cart/domain/use_cases/check_offer_existence_use_case.dart';
import 'core/features/add_to_cart/domain/use_cases/check_product_existence_use_case.dart';
import 'core/features/add_to_cart/domain/use_cases/increase_cart_offer_quantity_use_case.dart';
import 'core/features/add_to_cart/domain/use_cases/increase_cart_product_quantity_use_case.dart';
import 'features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'features/cart/data/data_source/cart_remote_data_source_implementation.dart';
import 'features/cart/data/repository_implementation/cart_repository_implementation.dart';
import 'features/cart/presentation/controller/cart_cubit.dart';
import 'features/favorite/domain/use_cases/delete_fake_like_use_case.dart';
import 'package:shopping/user/features/edit_profile/data/repository_implementation/edit_profile_repository_implementation.dart';
import 'package:shopping/user/features/edit_profile/domain/use_case/submit_edit_use_case.dart';
import '../shared/components/methods/authentication_methods/check_phone_existence/network/check_phone_existence_helper.dart';
import '../shared/services/location_services/get_user_current_position_helper.dart';
import '../shared/network_services/like_helper.dart';
import '../shared/network_services/get_place_name_helper.dart';
import '../shared/network_services/unlike_helper.dart';
import '../shared/features/authentication/domain/use_cases/check_email_existing_use_case.dart';
import '../shared/features/authentication/domain/use_cases/send_reset_password_email_use_case.dart';
import 'features/authentication/presentation/check_phone/controller/check_phone_cubit.dart';
import 'features/authentication/presentation/reset_password/controller/reset_password_cubit.dart';
import 'features/brands/data/data_source/brands_remote_data_source_abstraction.dart';
import 'features/brands/data/data_source/brands_remote_data_source_implementation.dart';
import 'features/brands/data/repository_implementation/brands_repository_implementation.dart';
import 'features/brands/domain/repository_abstraction/brands_repository_abstraction.dart';
import 'features/brands/domain/use_cases/get_user_brands_use_case.dart';
import '../shared/features/google_maps/domain/use_cases/get_place_name_use_case.dart';
import '../shared/features/google_maps/domain/use_cases/get_searched_places_use_case.dart';
import '../shared/features/google_maps/domain/use_cases/get_user_current_position_use_case.dart';
import '../shared/features/google_maps/presentation/map/controller/google_maps_cubit.dart';

import 'features/home_layout/presentation/controller/home_layout_cubit.dart';
import 'features/edit_profile/data/data_source/edit_profile_remote_data_source_abstraction.dart';
import 'features/edit_profile/data/data_source/edit_profile_remote_data_source_implementation.dart';
import 'features/edit_profile/domain/repository_abstraction/edit_profile_repository_abstraction.dart';
import 'features/edit_profile/domain/use_case/check_phone_existing_use_case.dart';
import 'features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import 'features/favorite/presentation/controller/favorite_cubit.dart';
import 'features/home/data/data_source/remote_data_source_abstraction.dart';
import 'features/home/data/repository_implementation/home_repository_implementation.dart';
import 'features/home/domain/repository_abstraction/home_repository_abstraction.dart';
import 'features/home/domain/use_cases/get_banners_use_case.dart';
import 'features/home/domain/use_cases/get_partitions_use_case.dart';
import 'features/home/domain/use_cases/get_top_rated_use_case.dart';
import 'features/home/data/data_source/remote_data_source_implementation.dart';
import 'features/home/presentation/controller/home_cubit.dart';
import 'features/splash/data/data_source/splash_remote_data_source_implementation.dart';
import 'package:dio/dio.dart';

final GetIt sl = GetIt.instance;

//PlayersCubit(getAllPlayersUseCase: GetAllPlayersUseCase(repository: PlayersRepositoryImplementation(playersLocalDataSource: PlayersLocalImplementationWithSQFLite(getHelper: SQFLiteGet(), insertHelper: SQFLiteInsert(), updateHelper: SQFLiteUpdate(), deleteHelper: SQFLiteDelete()),))),

Future<void> init() async {
  /// Features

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

  //DataSources
  sl.registerLazySingleton<LikeAndDislikeRemoteDataSourceAbstraction>(
    () => LikeAndDislikeRemoteDataSourceImplementation(
      likeHelper: sl<LikeHelper>(),
      unlikeHelper: sl<UnlikeHelper>(),
    ),
  );

  /// Select Item

  // Blocs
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
      checkCartOfferExistenceUseCase: sl<CheckCartOfferExistenceUseCase>(),
      addOfferToCartUseCase: sl<AddOfferToCartUseCase>(),
      checkOfferExistenceUseCase: sl<CheckOfferExistenceUseCase>(),
      checkProductExistenceUseCase: sl<CheckProductExistenceUseCase>(),
      increaseCartOfferQuantityUseCase: sl<IncreaseCartOfferQuantityUseCase>(),
    ),
  );

  // UseCases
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
  sl.registerLazySingleton<CheckCartProductExistenceUseCase>(
    () => CheckCartProductExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<CheckCartOfferExistenceUseCase>(
    () => CheckCartOfferExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<CheckProductExistenceUseCase>(
    () => CheckProductExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<CheckOfferExistenceUseCase>(
    () => CheckOfferExistenceUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<IncreaseCartProductQuantityUseCase>(
    () => IncreaseCartProductQuantityUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<IncreaseCartOfferQuantityUseCase>(
    () => IncreaseCartOfferQuantityUseCase(
      repositoryAbstraction: sl<AddToCartRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<AddToCartRepositoryAbstraction>(
    () => SelectItemRepositoryImplementation(
      remoteDataSourceAbstraction: sl<AddToCartRemoteDataSourceAbstraction>(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<AddToCartRemoteDataSourceAbstraction>(
    () => SelectItemRemoteDataSourceImplementation(
      addProductToCartHelper: sl<AddProductToCartHelper>(),
      addOfferToCartHelper: sl<AddOfferToCartHelper>(),
      checkProductExistenceHelper: sl<CheckProductExistenceHelper>(),
      checkOfferExistenceHelper: sl<CheckOfferExistenceHelper>(),
      increaseCartOfferQuantityHelper: sl<IncreaseCartOfferQuantityHelper>(),
      increaseCartProductQuantityHelper:
          sl<IncreaseCartProductQuantityHelper>(),
      checkCartProductExistenceHelper: sl<CheckCartProductExistenceHelper>(),
      checkCartOfferExistenceHelper: sl<CheckCartOfferExistenceHelper>(),
    ),
  );

  /// 1-Authentication

  final authenticationCheckEmailExistingUseCaseInstanceName =
      "authenticationCheckEmailExistingUseCase";
  final authenticationCheckPhoneExistingUseCaseInstanceName =
      "authenticationCheckPhoneExistingUseCase";
  final authenticationCreateAccountUseCaseInstanceName =
      "authenticationCreateAccountUseCase";
  final authenticationLoginWithEmailAndPasswordUseCaseInstanceName =
      "authenticationLoginWithEmailAndPasswordUseCase";
  final authenticationSendEmailVerificationUseCaseInstanceName =
      "authenticationSendEmailVerificationUseCase";
  final authenticationSendWhatsappVerificationUseCaseInstanceName =
      "authenticationSendWhatsappVerificationUseCase";
  final authenticationSetPinUseCaseInstanceName = "authenticationSetPinUseCase";
  final authenticationSendResetPasswordEmailUseCaseInstanceName =
      "authenticationSendResetPasswordEmailUseCase";
  final authenticationGetUserUseCaseInstanceName =
      "authenticationGetUserUseCase";
  final authenticationGetLikesUseCaseInstanceName =
      "authenticationGetLikesUseCase";
  final authenticationRefreshTokenUseCaseInstanceName =
      "authenticationRefreshTokenUseCase";
  final authenticationDeleteFakeAuthAccountUseCaseInstanceName =
      "authenticationDeleteFakeAuthAccountUseCase";
  final authenticationDeleteFakeImageUseCaseInstanceName =
      "authenticationDeleteFakeImageUseCase";

  final authenticationRepositoryAbstractionInstanceName =
      "authenticationRepositoryAbstraction";

  final authenticationRemoteDataSourceAbstractionInstanceName =
      "authenticationRemoteDataSourceAbstraction";

  // Blocs
  sl.registerFactory<RegisterCubit>(
    () => RegisterCubit(
      loginWithEmailAndPasswordUseCase: sl<LoginWithEmailAndPasswordUseCase>(
        instanceName:
            authenticationLoginWithEmailAndPasswordUseCaseInstanceName,
      ),
      checkEmailExistingUseCase: sl<CheckEmailExistingUseCase>(
        instanceName: authenticationCheckEmailExistingUseCaseInstanceName,
      ),
      getUserUseCase: sl<GetUserUseCase>(
        instanceName: authenticationGetUserUseCaseInstanceName,
      ),
      getLikesUseCase: sl<GetLikesUseCase>(
        instanceName: authenticationGetLikesUseCaseInstanceName,
      ),
      deleteFakeAuthAccountUseCase: sl<DeleteFakeAuthAccountUseCase>(
        instanceName: authenticationDeleteFakeAuthAccountUseCaseInstanceName,
      ),
      deleteFakeImageUseCase: sl<DeleteFakeImageUseCase>(
        instanceName: authenticationDeleteFakeImageUseCaseInstanceName,
      ),
    ),
  );
  sl.registerFactory<CheckMailCubit>(
    () => CheckMailCubit(
      sendEmailVerificationUseCase: sl<SendEmailVerificationUseCase>(
        instanceName: authenticationSendEmailVerificationUseCaseInstanceName,
      ),
    ),
  );
  sl.registerFactory<CheckPhoneCubit>(
    () => CheckPhoneCubit(
      sendWhatsappVerificationUseCase: sl<SendWhatsappVerificationUseCase>(
        instanceName: authenticationSendWhatsappVerificationUseCaseInstanceName,
      ),
    ),
  );
  sl.registerFactory<CreateAccountCubit>(
    () => CreateAccountCubit(
      checkPhoneExistingUseCase: sl<CheckPhoneExistingUseCase>(
        instanceName: authenticationCheckPhoneExistingUseCaseInstanceName,
      ),
      createAccountUseCase: sl<CreateAccountUseCase>(
        instanceName: authenticationCreateAccountUseCaseInstanceName,
      ),
    ),
  );
  sl.registerFactory<PaymentPinCubit>(
    () => PaymentPinCubit(
      setPinUseCase: sl<SetPinUseCase>(
        instanceName: authenticationSetPinUseCaseInstanceName,
      ),
    ),
  );
  sl.registerFactory<ForgetPasswordCubit>(
    () => ForgetPasswordCubit(
      checkEmailExistingUseCase: sl<CheckEmailExistingUseCase>(
        instanceName: authenticationCheckEmailExistingUseCaseInstanceName,
      ),
    ),
  );
  sl.registerFactory<ResetPasswordCubit>(
    () => ResetPasswordCubit(
      sendResetPasswordEmailUseCase: sl<SendResetPasswordEmailUseCase>(
        instanceName: authenticationSendResetPasswordEmailUseCaseInstanceName,
      ),
    ),
  );
  sl.registerFactory(
    () => RemindMeCubit(
      refreshTokenUseCase: sl<RefreshTokenUseCase>(
        instanceName: authenticationRefreshTokenUseCaseInstanceName,
      ),
      getUserUseCase: sl<GetUserUseCase>(
        instanceName: authenticationGetUserUseCaseInstanceName,
      ),
      getLikesUseCase: sl<GetLikesUseCase>(
        instanceName: authenticationGetLikesUseCaseInstanceName,
      ),
    ),
  );

  // UseCases
  sl.registerLazySingleton<CheckEmailExistingUseCase>(
    () => CheckEmailExistingUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationCheckEmailExistingUseCaseInstanceName,
  );
  sl.registerLazySingleton<CheckPhoneExistingUseCase>(
    () => CheckPhoneExistingUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationCheckPhoneExistingUseCaseInstanceName,
  );
  sl.registerLazySingleton<CreateAccountUseCase>(
    () => CreateAccountUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationCreateAccountUseCaseInstanceName,
  );
  sl.registerLazySingleton<LoginWithEmailAndPasswordUseCase>(
    () => LoginWithEmailAndPasswordUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationLoginWithEmailAndPasswordUseCaseInstanceName,
  );
  sl.registerLazySingleton<SendEmailVerificationUseCase>(
    () => SendEmailVerificationUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationSendEmailVerificationUseCaseInstanceName,
  );
  sl.registerLazySingleton<SendWhatsappVerificationUseCase>(
    () => SendWhatsappVerificationUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationSendWhatsappVerificationUseCaseInstanceName,
  );
  sl.registerLazySingleton<SetPinUseCase>(
    () => SetPinUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationSetPinUseCaseInstanceName,
  );
  sl.registerLazySingleton<SendResetPasswordEmailUseCase>(
    () => SendResetPasswordEmailUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationSendResetPasswordEmailUseCaseInstanceName,
  );
  sl.registerLazySingleton<GetUserUseCase>(
    () => GetUserUseCase(
      repositoryAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationGetUserUseCaseInstanceName,
  );
  sl.registerLazySingleton<GetLikesUseCase>(
    () => GetLikesUseCase(
      repositoryAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationGetLikesUseCaseInstanceName,
  );
  sl.registerLazySingleton<RefreshTokenUseCase>(
    () => RefreshTokenUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationRefreshTokenUseCaseInstanceName,
  );
  sl.registerLazySingleton<DeleteFakeAuthAccountUseCase>(
    () => DeleteFakeAuthAccountUseCase(
      repositoryAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationDeleteFakeAuthAccountUseCaseInstanceName,
  );
  sl.registerLazySingleton<DeleteFakeImageUseCase>(
    () => DeleteFakeImageUseCase(
      repositoryAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: authenticationRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: authenticationDeleteFakeImageUseCaseInstanceName,
  );

  //Repository
  sl.registerLazySingleton<AuthenticationRepoAbstraction>(
    () => AuthenticationRepoImpl(
      authenticationRemoteDataSourceAbstraction:
          sl<AuthenticationRemoteDataSourceAbstraction>(
            instanceName: authenticationRemoteDataSourceAbstractionInstanceName,
          ),
    ),
    instanceName: authenticationRepositoryAbstractionInstanceName,
  );

  //DataSources
  sl.registerLazySingleton<AuthenticationRemoteDataSourceAbstraction>(
    () => AuthenticationRemoteDataSourceImplementation(
      checkEmailExistenceHelper: sl<CheckEmailExistenceHelper>(),
      checkPhoneExistenceHelper: sl<CheckPhoneExistenceHelper>(),
      sendEmailVerificationHelper: sl<SendEmailVerificationHelper>(),
      sendWhatsappVerificationHelper: sl<SendWhatsappVerificationHelper>(),
      setPinHelper: sl<SetPinHelper>(),
      loginHelper: sl<LoginHelper>(),
      createAccountHelper: sl<CreateAccountHelper>(),
      sendResetPasswordEmailHelper: sl<SendResetPasswordEmailHelper>(),
      getLikesHelper: sl<GetLikesHelper>(),
      getUserDataHelper: sl<GetUserDataHelper>(),
      deleteFakeAuthAccountHelper: sl<DeleteFakeAuthAccountHelper>(),
      deleteFakeImageHelper: sl<DeleteFakeImageHelper>(),
      refreshTokenHelper: sl<RefreshTokenHelper>(),
    ),
    instanceName: authenticationRemoteDataSourceAbstractionInstanceName,
  );

  /// 2- Splash

  final splashRefreshTokenUseCaseInstanceName = "splashRefreshTokenUseCase";
  final splashGetUserUseCaseInstanceName = "splashGetUserUseCase";
  final splashGetLikesUseCaseInstanceName = "splashGetLikesUseCase";

  final splashRepositoryAbstractionInstanceName = "splashRepositoryAbstraction";

  final splashRemoteDataSourceAbstractionInstanceName =
      "splashRemoteDataSourceAbstraction";

  // Blocs
  sl.registerFactory<SplashCubit>(
    () => SplashCubit(
      refreshTokenUseCase: sl<RefreshTokenUseCase>(
        instanceName: splashRefreshTokenUseCaseInstanceName,
      ),
      getUserUseCase: sl<GetUserUseCase>(
        instanceName: splashGetUserUseCaseInstanceName,
      ),
      getLikesUseCase: sl<GetLikesUseCase>(
        instanceName: splashGetLikesUseCaseInstanceName,
      ),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetUserUseCase>(
    () => GetUserUseCase(
      repositoryAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: splashRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: splashGetUserUseCaseInstanceName,
  );
  sl.registerLazySingleton<GetLikesUseCase>(
    () => GetLikesUseCase(
      repositoryAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: splashRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: splashGetLikesUseCaseInstanceName,
  );
  sl.registerLazySingleton<RefreshTokenUseCase>(
    () => RefreshTokenUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: splashRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: splashRefreshTokenUseCaseInstanceName,
  );

  //Repository
  sl.registerLazySingleton<AuthenticationRepoAbstraction>(
    () => SplashRepositoryImplementation(
      remoteDataSourceAbstraction:
          sl<AuthenticationRemoteDataSourceAbstraction>(
            instanceName: splashRemoteDataSourceAbstractionInstanceName,
          ),
    ),
    instanceName: splashRepositoryAbstractionInstanceName,
  );

  //DataSources
  sl.registerLazySingleton<AuthenticationRemoteDataSourceAbstraction>(
    () => SplashRemoteDataSourceImplementation(
      refreshTokenHelper: sl<RefreshTokenHelper>(),
      getUserHelper: sl<GetUserDataHelper>(),
      getLikesHelper: sl<GetLikesHelper>(),
    ),
    instanceName: splashRemoteDataSourceAbstractionInstanceName,
  );

  /// 3-Google Maps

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

  /// 4-Home Layout

  final homeLayoutRefreshTokenUseCaseInstanceName =
      "homeLayoutRefreshTokenUseCase";
  final homeLayoutGetUserUseCaseInstanceName = "homeLayoutGetUserUseCase";
  final homeLayoutGetLikesUseCaseInstanceName = "homeLayoutGetLikesUseCase";

  final homeLayoutRepositoryAbstractionInstanceName =
      "homeLayoutRepositoryAbstraction";

  final homeLayoutRemoteDataSourceAbstractionInstanceName =
      "homeLayoutRemoteDataSourceAbstraction";

  // Bloc
  sl.registerFactory<HomeLayoutCubit>(
    () => HomeLayoutCubit(
      refreshTokenUseCase: sl<RefreshTokenUseCase>(
        instanceName: homeLayoutRefreshTokenUseCaseInstanceName,
      ),
      getUserUseCase: sl<GetUserUseCase>(
        instanceName: homeLayoutGetUserUseCaseInstanceName,
      ),
      getLikesUseCase: sl<GetLikesUseCase>(
        instanceName: homeLayoutGetLikesUseCaseInstanceName,
      ),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetUserUseCase>(
    () => GetUserUseCase(
      repositoryAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: homeLayoutRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: homeLayoutGetUserUseCaseInstanceName,
  );
  sl.registerLazySingleton<GetLikesUseCase>(
    () => GetLikesUseCase(
      repositoryAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: homeLayoutRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: homeLayoutGetLikesUseCaseInstanceName,
  );
  sl.registerLazySingleton<RefreshTokenUseCase>(
    () => RefreshTokenUseCase(
      repoAbstraction: sl<AuthenticationRepoAbstraction>(
        instanceName: homeLayoutRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: homeLayoutRefreshTokenUseCaseInstanceName,
  );

  // Repository
  sl.registerLazySingleton<AuthenticationRepoAbstraction>(
    () => HomeLayoutRepositoryImplementation(
      remoteDataSourceAbstraction:
          sl<AuthenticationRemoteDataSourceAbstraction>(
            instanceName: homeLayoutRemoteDataSourceAbstractionInstanceName,
          ),
    ),
    instanceName: homeLayoutRepositoryAbstractionInstanceName,
  );

  // DataSources
  sl.registerLazySingleton<AuthenticationRemoteDataSourceAbstraction>(
    () => HomeLayoutRemoteDataSourceImplementation(
      refreshTokenHelper: sl<RefreshTokenHelper>(),
      getUserHelper: sl<GetUserDataHelper>(),
      getLikesHelper: sl<GetLikesHelper>(),
    ),
    instanceName: homeLayoutRemoteDataSourceAbstractionInstanceName,
  );

  /// 5-Home

  final homeGetProductUseCaseInstanceName = "homeGetProductUseCase";
  final homeGetOfferUseCaseInstanceName = "homeGetOfferUseCase";

  final homeRepositoryAbstractionInstanceName = "homeRepositoryAbstraction";

  final homeRemoteDataSourceAbstractionInstanceName =
      "homeRemoteDataSourceAbstraction";

  // Blocs
  sl.registerFactory<HomeCubit>(
    () => HomeCubit(
      getProductUseCase: sl<GetProductUseCase>(
        instanceName: homeGetProductUseCaseInstanceName,
      ),
      getOfferUseCase: sl<GetOfferUseCase>(
        instanceName: homeGetOfferUseCaseInstanceName,
      ),
      getBannersUseCase: sl<GetBannersUseCase>(),
      getPartitionsUseCase: sl<GetPartitionsUseCase>(),
      getTopRatedUseCase: sl<GetTopRatedUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetPartitionsUseCase>(
    () => GetPartitionsUseCase(
      repositoryAbstraction: sl<HomeRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetBannersUseCase>(
    () => GetBannersUseCase(
      repositoryAbstraction: sl<HomeRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetTopRatedUseCase>(
    () => GetTopRatedUseCase(
      repositoryAbstraction: sl<HomeRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetProductUseCase>(
    () => GetProductUseCase(
      repositoryAbstraction: sl<GetItemRepositoryAbstraction>(
        instanceName: homeRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: homeGetProductUseCaseInstanceName,
  );
  sl.registerLazySingleton<GetOfferUseCase>(
    () => GetOfferUseCase(
      repositoryAbstraction: sl<GetItemRepositoryAbstraction>(
        instanceName: homeRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: homeGetOfferUseCaseInstanceName,
  );
  // Repository
  sl.registerLazySingleton<HomeRepositoryImplementation>(
    () => HomeRepositoryImplementation(
      homeRemoteDataSourceAbstraction: sl<HomeRemoteDataSourceAbstraction>(),
      getItemsRemoteDataSourceAbstraction:
          sl<GetItemRemoteDataSourceAbstraction>(
            instanceName: homeRemoteDataSourceAbstractionInstanceName,
          ),
    ),
  );

  sl.registerLazySingleton<HomeRepositoryAbstraction>(
    () => sl<HomeRepositoryImplementation>(),
  );

  sl.registerLazySingleton<GetItemRepositoryAbstraction>(
    () => sl<HomeRepositoryImplementation>(),
    instanceName: homeRepositoryAbstractionInstanceName,
  );

  // DataSources
  sl.registerLazySingleton<HomeRemoteDataSourceImplementation>(
    () => HomeRemoteDataSourceImplementation(
      getBannersHelper: sl<GetBannersHelper>(),
      getPartitionsHelper: sl<GetPartitionsHelper>(),
      getTopRatedHelper: sl<GetTopRatedHelper>(),
      getProductHelper: sl<GetProductHelper>(),
      getOfferHelper: sl<GetOfferHelper>(),
    ),
  );

  sl.registerLazySingleton<HomeRemoteDataSourceAbstraction>(
    () => sl<HomeRemoteDataSourceImplementation>(),
  );

  sl.registerLazySingleton<GetItemRemoteDataSourceAbstraction>(
    () => sl<HomeRemoteDataSourceImplementation>(),
    instanceName: homeRemoteDataSourceAbstractionInstanceName,
  );

  /// 6-Favorite

  final favoriteGetProductUseCaseInstanceName = "favoriteGetProductUseCase";
  final favoriteGetOfferUseCaseInstanceName = "favoriteGetOfferUseCase";

  final favoriteRepositoryAbstractionInstanceName =
      "favoriteRepositoryAbstraction";

  final favoriteRemoteDataSourceAbstractionInstanceName =
      "favoriteRemoteDataSourceAbstraction";

  // Blocs
  sl.registerFactory<FavoriteCubit>(
    () => FavoriteCubit(
      getOfferUseCase: sl<GetOfferUseCase>(
        instanceName: favoriteGetOfferUseCaseInstanceName,
      ),
      getProductUseCase: sl<GetProductUseCase>(
        instanceName: favoriteGetProductUseCaseInstanceName,
      ),
      deleteFakeLikeUseCase: sl<DeleteFakeLikeUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<GetProductUseCase>(
    () => GetProductUseCase(
      repositoryAbstraction: sl<GetItemRepositoryAbstraction>(
        instanceName: favoriteRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: favoriteGetProductUseCaseInstanceName,
  );
  sl.registerLazySingleton<GetOfferUseCase>(
    () => GetOfferUseCase(
      repositoryAbstraction: sl<GetItemRepositoryAbstraction>(
        instanceName: favoriteRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: favoriteGetOfferUseCaseInstanceName,
  );
  sl.registerLazySingleton<DeleteFakeLikeUseCase>(
    () => DeleteFakeLikeUseCase(
      repositoryAbstraction: sl<FavoriteRepositoryAbstraction>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<FavoriteRepositoryImplementation>(
    () => FavoriteRepositoryImplementation(
      favoriteRemoteDataSourceAbstraction:
          sl<FavoriteRemoteDataSourceAbstraction>(),
      getItemRemoteDataSourceAbstraction:
          sl<GetItemRemoteDataSourceAbstraction>(
            instanceName: favoriteRemoteDataSourceAbstractionInstanceName,
          ),
    ),
  );

  sl.registerLazySingleton<FavoriteRepositoryAbstraction>(
    () => sl<FavoriteRepositoryImplementation>(),
  );

  sl.registerLazySingleton<GetItemRepositoryAbstraction>(
    () => sl<FavoriteRepositoryImplementation>(),
    instanceName: favoriteRepositoryAbstractionInstanceName,
  );

  // DataSources
  sl.registerLazySingleton<FavoriteRemoteDataSourceImplementation>(
    () => FavoriteRemoteDataSourceImplementation(
      getProductHelper: sl<GetProductHelper>(),
      getOfferHelper: sl<GetOfferHelper>(),
      deleteFakeLikeHelper: sl<DeleteFakeLikeHelper>(),
    ),
  );

  sl.registerLazySingleton<FavoriteRemoteDataSourceAbstraction>(
    () => sl<FavoriteRemoteDataSourceImplementation>(),
  );

  sl.registerLazySingleton<GetItemRemoteDataSourceAbstraction>(
    () => sl<FavoriteRemoteDataSourceImplementation>(),
    instanceName: favoriteRemoteDataSourceAbstractionInstanceName,
  );

  /// 7-Edit Profile

  // Blocs

  sl.registerFactory<EditProfileCubit>(
    () => EditProfileCubit(
      submitEditUseCase: sl<SubmitEditUseCase>(),
      editProfileCheckPhoneExistingUseCase:
          sl<EditProfileCheckPhoneExistingUseCase>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton<SubmitEditUseCase>(
    () => SubmitEditUseCase(
      repositoryAbstraction: sl<EditProfileRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<EditProfileCheckPhoneExistingUseCase>(
    () => EditProfileCheckPhoneExistingUseCase(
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
      checkPhoneExistenceHelper: sl<CheckPhoneExistenceHelper>(),
    ),
  );

  /// 8- Brands

  // Blocs

  sl.registerFactory<BrandsCubit>(
    () => BrandsCubit(getBrandsUseCase: sl<GetUserBrandsUseCase>()),
  );

  // UseCases
  sl.registerLazySingleton<GetUserBrandsUseCase>(
    () => GetUserBrandsUseCase(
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

  /// 9- Brand items

  final String brandItemsGetProductUseCaseInstanceName =
      "brandItemsGetProductUseCase";

  final String brandItemsRepositoryAbstractionInstanceName =
      "brandItemsRepositoryAbstraction";

  final String brandItemsRemoteDataSourceAbstractionInstanceName =
      "brandItemsRemoteDataSourceAbstraction";

  // Blocs

  sl.registerFactory<BrandItemsCubit>(
    () => BrandItemsCubit(
      getCategoriesUseCase: sl<GetCategoriesUseCase>(),
      getCategoryProductsUseCase: sl<GetCategoryProductsUseCase>(),
      loadMoreCategoryProductsUseCase: sl<LoadMoreCategoryProductsUseCase>(),
      getBrandOffersUseCase: sl<GetBrandOffersUseCase>(),
      loadMoreBrandOffersUseCase: sl<LoadMoreBrandOffersUseCase>(),
      getSearchedProductsAndOffersUseCase:
          sl<GetSearchedProductsAndOffersUseCase>(),
      getProductUseCase: sl<GetProductUseCase>(
        instanceName: brandItemsGetProductUseCaseInstanceName,
      ),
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
  sl.registerLazySingleton<GetBrandOffersUseCase>(
    () => GetBrandOffersUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<LoadMoreBrandOffersUseCase>(
    () => LoadMoreBrandOffersUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetSearchedProductsAndOffersUseCase>(
    () => GetSearchedProductsAndOffersUseCase(
      repositoryAbstraction: sl<BrandItemsRepositoryAbstraction>(),
    ),
  );
  sl.registerLazySingleton<GetProductUseCase>(
    () => GetProductUseCase(
      repositoryAbstraction: sl<GetItemRepositoryAbstraction>(
        instanceName: brandItemsRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: brandItemsGetProductUseCaseInstanceName,
  );
  // Repository
  sl.registerLazySingleton<BrandItemsRepositoryImplementation>(
    () => BrandItemsRepositoryImplementation(
      brandItemsRemoteDataSourceAbstraction:
          sl<BrandItemsRemoteDataSourceAbstraction>(),
      getItemRemoteDataSourceAbstraction:
          sl<GetItemRemoteDataSourceAbstraction>(
            instanceName: brandItemsRemoteDataSourceAbstractionInstanceName,
          ),
    ),
  );

  sl.registerLazySingleton<BrandItemsRepositoryAbstraction>(
    () => sl<BrandItemsRepositoryImplementation>(),
  );

  sl.registerLazySingleton<GetItemRepositoryAbstraction>(
    () => sl<BrandItemsRepositoryImplementation>(),
    instanceName: brandItemsRepositoryAbstractionInstanceName,
  );

  // DataSources
  sl.registerLazySingleton<BrandItemsRemoteDataSourceImplementation>(
    () => BrandItemsRemoteDataSourceImplementation(
      getCategoriesHelper: sl<GetCategoriesHelper>(),
      getCategoryProductsHelper: sl<GetCategoryProductsHelper>(),
      loadMoreCategoryProductsHelper: sl<LoadMoreCategoryProductsHelper>(),
      getBrandOffersHelper: sl<GetBrandOffersHelper>(),
      loadMoreBrandOffersHelper: sl<LoadMoreBrandOffersHelper>(),
      getSearchedProductsAndOffersHelper:
          sl<GetSearchedProductsAndOffersHelper>(),
      getProductHelper: sl<GetProductHelper>(),
      getOfferHelper: sl<GetOfferHelper>(),
    ),
  );

  sl.registerLazySingleton<BrandItemsRemoteDataSourceAbstraction>(
    () => sl<BrandItemsRemoteDataSourceImplementation>(),
  );

  sl.registerLazySingleton<GetItemRemoteDataSourceAbstraction>(
    () => sl<BrandItemsRemoteDataSourceImplementation>(),
    instanceName: brandItemsRemoteDataSourceAbstractionInstanceName,
  );

  /// 10-Cart

  final cartGetProductUseCaseInstanceName = "cartGetProductUseCase";
  final cartGetOfferUseCaseInstanceName = "cartGetOfferUseCase";

  final cartRepositoryAbstractionInstanceName = "cartRepositoryAbstraction";

  final cartRemoteDataSourceAbstractionInstanceName =
      "cartRemoteDataSourceAbstraction";

  // Blocs
  sl.registerFactory<CartCubit>(
    () => CartCubit(
      getProductUseCase: sl<GetProductUseCase>(
        instanceName: cartGetProductUseCaseInstanceName,
      ),
      getOfferUseCase: sl<GetOfferUseCase>(
        instanceName: cartGetOfferUseCaseInstanceName,
      ),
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
  sl.registerLazySingleton<GetProductUseCase>(
    () => GetProductUseCase(
      repositoryAbstraction: sl<GetItemRepositoryAbstraction>(
        instanceName: cartRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: cartGetProductUseCaseInstanceName,
  );
  sl.registerLazySingleton<GetOfferUseCase>(
    () => GetOfferUseCase(
      repositoryAbstraction: sl<GetItemRepositoryAbstraction>(
        instanceName: cartRepositoryAbstractionInstanceName,
      ),
    ),
    instanceName: cartGetOfferUseCaseInstanceName,
  );
  // Repository
  sl.registerLazySingleton<CartRepositoryImplementation>(
    () => CartRepositoryImplementation(
      remoteDataSourceAbstraction: sl<CartRemoteDataSourceAbstraction>(),
      getItemsRemoteDataSourceAbstraction:
          sl<GetItemRemoteDataSourceAbstraction>(
            instanceName: cartRemoteDataSourceAbstractionInstanceName,
          ),
    ),
  );

  sl.registerLazySingleton<CartRepositoryAbstraction>(
    () => sl<CartRepositoryImplementation>(),
  );

  sl.registerLazySingleton<GetItemRepositoryAbstraction>(
    () => sl<CartRepositoryImplementation>(),
    instanceName: cartRepositoryAbstractionInstanceName,
  );

  // DataSources
  sl.registerLazySingleton<CartRemoteDataSourceImplementation>(
    () => CartRemoteDataSourceImplementation(
      getCartItemsHelper: sl<GetCartItemsHelper>(),
      getProductHelper: sl<GetProductHelper>(),
      getOfferHelper: sl<GetOfferHelper>(),
      removeItemFromCartHelper: sl<RemoveItemFromCartHelper>(),
    ),
  );

  sl.registerLazySingleton<CartRemoteDataSourceAbstraction>(
    () => sl<CartRemoteDataSourceImplementation>(),
  );

  sl.registerLazySingleton<GetItemRemoteDataSourceAbstraction>(
    () => sl<CartRemoteDataSourceImplementation>(),
    instanceName: cartRemoteDataSourceAbstractionInstanceName,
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

  // Dio Helpers
  sl.registerLazySingleton<SendEmailVerificationHelper>(
    () => SendEmailVerificationHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<SendWhatsappVerificationHelper>(
    () => SendWhatsappVerificationHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetPlaceNameHelper>(
    () => GetPlaceNameHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetSearchedPlacesHelper>(
    () => GetSearchedPlacesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<LoginHelper>(() => LoginHelper(dio: sl<Dio>()));
  sl.registerLazySingleton<RefreshTokenHelper>(
    () => RefreshTokenHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<CheckEmailExistenceHelper>(
    () => CheckEmailExistenceHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<CheckPhoneExistenceHelper>(
    () => CheckPhoneExistenceHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<CreateAccountHelper>(
    () => CreateAccountHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<SetPinHelper>(() => SetPinHelper(dio: sl<Dio>()));
  sl.registerLazySingleton<SendResetPasswordEmailHelper>(
    () => SendResetPasswordEmailHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetUserDataHelper>(
    () => GetUserDataHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetPartitionsHelper>(
    () => GetPartitionsHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetBannersHelper>(
    () => GetBannersHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetTopRatedHelper>(
    () => GetTopRatedHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetLikesHelper>(
    () => GetLikesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<LikeHelper>(() => LikeHelper(dio: sl<Dio>()));
  sl.registerLazySingleton<UnlikeHelper>(() => UnlikeHelper(dio: sl<Dio>()));
  sl.registerLazySingleton<GetOfferHelper>(
    () => GetOfferHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetProductHelper>(
    () => GetProductHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetBrandOffersHelper>(
    () => GetBrandOffersHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<DeleteFakeLikeHelper>(
    () => DeleteFakeLikeHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<SubmitEditHelper>(
    () => SubmitEditHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<SetUserLocationHelper>(
    () => SetUserLocationHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetBrandsHelper>(
    () => GetBrandsHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetCategoriesHelper>(
    () => GetCategoriesHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetCategoryProductsHelper>(
    () => GetCategoryProductsHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<LoadMoreCategoryProductsHelper>(
    () => LoadMoreCategoryProductsHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<LoadMoreBrandOffersHelper>(
    () => LoadMoreBrandOffersHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetSearchedProductsAndOffersHelper>(
    () => GetSearchedProductsAndOffersHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<DeleteFakeAuthAccountHelper>(
    () => DeleteFakeAuthAccountHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<DeleteFakeImageHelper>(
    () => DeleteFakeImageHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<AddProductToCartHelper>(
    () => AddProductToCartHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<AddOfferToCartHelper>(
    () => AddOfferToCartHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<CheckCartProductExistenceHelper>(
    () => CheckCartProductExistenceHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<CheckCartOfferExistenceHelper>(
    () => CheckCartOfferExistenceHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<CheckProductExistenceHelper>(
    () => CheckProductExistenceHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<CheckOfferExistenceHelper>(
    () => CheckOfferExistenceHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<IncreaseCartProductQuantityHelper>(
    () => IncreaseCartProductQuantityHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<IncreaseCartOfferQuantityHelper>(
    () => IncreaseCartOfferQuantityHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<GetCartItemsHelper>(
    () => GetCartItemsHelper(dio: sl<Dio>()),
  );
  sl.registerLazySingleton<RemoveItemFromCartHelper>(
    () => RemoveItemFromCartHelper(dio: sl<Dio>()),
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

  // Form fields
  sl.registerFactory<EmailFormFieldCubit>(() => EmailFormFieldCubit());
  sl.registerFactory<PasswordFormFieldCubit>(() => PasswordFormFieldCubit());
  sl.registerFactory<ConditionalEmailFormFieldCubit>(
    () => ConditionalEmailFormFieldCubit(),
  );
  sl.registerFactory<ForgetPasswordEmailCubit>(
    () => ForgetPasswordEmailCubit(),
  );
  sl.registerFactory<PhoneFormFieldCubit>(() => PhoneFormFieldCubit());
  sl.registerFactory<NameFormFieldCubit>(() => NameFormFieldCubit());
  sl.registerFactory<LocationFormFieldCubit>(() => LocationFormFieldCubit());
}
