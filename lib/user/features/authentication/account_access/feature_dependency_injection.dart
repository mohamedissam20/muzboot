import 'package:app_links/app_links.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/data/data.dart'
    as account_access_data;
import 'package:shopping/user/features/authentication/account_access/domain/domain.dart'
    as account_access_domain;
import 'package:shopping/user/features/authentication/account_access/presentation/presentation.dart'
    as account_access_presentation;
import 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';

void registerAccountAccessFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<AppLinks>()) {
    serviceLocator.registerSingleton<AppLinks>(AppLinks());
  }

  serviceLocator.registerLazySingleton<
    account_access_domain.OAuthCallbackStreamAbstraction
  >(
    () => account_access_data.OAuthCallbackDataSource(
      appLinks: serviceLocator<AppLinks>(),
    ),
  );
  serviceLocator
      .registerLazySingleton<account_access_data.LocalDataSourceAbstraction>(
        () => account_access_data.LocalDataSourceImplementation(
          cacheHelper: serviceLocator<CacheHelper>(),
          secureStorageHelper: serviceLocator<SecureStorageHelper>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_data.RemoteDataSourceAbstraction>(
        () => account_access_data.RemoteDataSourceImplementation(
          dioHelper: serviceLocator<DioHelper>(),
          configuration: serviceLocator<SupabaseRestConfiguration>(),
        ),
      );
  serviceLocator.registerLazySingleton<
    account_access_domain.AccountAccessRepositoryAbstraction
  >(
    () => account_access_data.AccountAccessRepositoryImplementation(
      remoteDataSourceAbstraction:
          serviceLocator<account_access_data.RemoteDataSourceAbstraction>(),
      localDataSourceAbstraction:
          serviceLocator<account_access_data.LocalDataSourceAbstraction>(),
      configuration: serviceLocator<SupabaseRestConfiguration>(),
    ),
  );

  serviceLocator
      .registerLazySingleton<account_access_domain.LoadRememberedEmailUseCase>(
        () => account_access_domain.LoadRememberedEmailUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.SaveRememberedEmailUseCase>(
        () => account_access_domain.SaveRememberedEmailUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );

  serviceLocator
      .registerLazySingleton<account_access_domain.SignUpWithEmailUseCase>(
        () => account_access_domain.SignUpWithEmailUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.RequestPhoneOtpUseCase>(
        () => account_access_domain.RequestPhoneOtpUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );
  serviceLocator.registerLazySingleton<
    account_access_domain.SignInWithEmailPasswordUseCase
  >(
    () => account_access_domain.SignInWithEmailPasswordUseCase(
      accountAccessRepositoryAbstraction:
          serviceLocator<
            account_access_domain.AccountAccessRepositoryAbstraction
          >(),
      supabaseSessionRepositoryAbstraction:
          serviceLocator<SupabaseSessionRepositoryAbstraction>(),
      userProfileRepositoryAbstraction:
          serviceLocator<UserProfileRepositoryAbstraction>(),
    ),
  );
  serviceLocator
      .registerLazySingleton<account_access_domain.VerifyAccountCodeUseCase>(
        () => account_access_domain.VerifyAccountCodeUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
          userProfileRepositoryAbstraction:
              serviceLocator<UserProfileRepositoryAbstraction>(),
        ),
      );
  serviceLocator.registerLazySingleton<
    account_access_domain.ResendVerificationCodeUseCase
  >(
    () => account_access_domain.ResendVerificationCodeUseCase(
      accountAccessRepositoryAbstraction:
          serviceLocator<
            account_access_domain.AccountAccessRepositoryAbstraction
          >(),
    ),
  );
  serviceLocator
      .registerLazySingleton<account_access_domain.RestoreAccountAccessUseCase>(
        () => account_access_domain.RestoreAccountAccessUseCase(
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
          userProfileRepositoryAbstraction:
              serviceLocator<UserProfileRepositoryAbstraction>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.SignOutAccountUseCase>(
        () => account_access_domain.SignOutAccountUseCase(
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.StartOAuthSignInUseCase>(
        () => account_access_domain.StartOAuthSignInUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.CompleteOAuthSignInUseCase>(
        () => account_access_domain.CompleteOAuthSignInUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
          userProfileRepositoryAbstraction:
              serviceLocator<UserProfileRepositoryAbstraction>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.CancelOAuthSignInUseCase>(
        () => account_access_domain.CancelOAuthSignInUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );
  serviceLocator.registerLazySingleton<
    account_access_domain.RequestPasswordRecoveryUseCase
  >(
    () => account_access_domain.RequestPasswordRecoveryUseCase(
      accountAccessRepositoryAbstraction:
          serviceLocator<
            account_access_domain.AccountAccessRepositoryAbstraction
          >(),
    ),
  );
  serviceLocator.registerLazySingleton<
    account_access_domain.CompletePasswordRecoveryUseCase
  >(
    () => account_access_domain.CompletePasswordRecoveryUseCase(
      accountAccessRepositoryAbstraction:
          serviceLocator<
            account_access_domain.AccountAccessRepositoryAbstraction
          >(),
      supabaseSessionRepositoryAbstraction:
          serviceLocator<SupabaseSessionRepositoryAbstraction>(),
      userProfileRepositoryAbstraction:
          serviceLocator<UserProfileRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<
    account_access_presentation.AccountAccessCubit
  >(
    () => account_access_presentation.AccountAccessCubit(
      oauthCallbackDataSource:
          serviceLocator<
            account_access_domain.OAuthCallbackStreamAbstraction
          >(),
      configuration: serviceLocator<SupabaseRestConfiguration>(),
      loadRememberedEmailUseCase:
          serviceLocator<account_access_domain.LoadRememberedEmailUseCase>(),
      saveRememberedEmailUseCase:
          serviceLocator<account_access_domain.SaveRememberedEmailUseCase>(),
      emailFormFieldCubit: serviceLocator<EmailFormFieldCubit>(),
      passwordFormFieldCubit: serviceLocator<PasswordFormFieldCubit>(),
      confirmPasswordFormFieldCubit: serviceLocator<PasswordFormFieldCubit>(),
      recoveryPasswordFormFieldCubit: serviceLocator<PasswordFormFieldCubit>(),
      signUpWithEmailUseCase:
          serviceLocator<account_access_domain.SignUpWithEmailUseCase>(),
      requestPhoneOtpUseCase:
          serviceLocator<account_access_domain.RequestPhoneOtpUseCase>(),
      signInWithEmailPasswordUseCase:
          serviceLocator<
            account_access_domain.SignInWithEmailPasswordUseCase
          >(),
      verifyAccountCodeUseCase:
          serviceLocator<account_access_domain.VerifyAccountCodeUseCase>(),
      resendVerificationCodeUseCase:
          serviceLocator<account_access_domain.ResendVerificationCodeUseCase>(),
      restoreAccountAccessUseCase:
          serviceLocator<account_access_domain.RestoreAccountAccessUseCase>(),
      signOutAccountUseCase:
          serviceLocator<account_access_domain.SignOutAccountUseCase>(),
      startOAuthSignInUseCase:
          serviceLocator<account_access_domain.StartOAuthSignInUseCase>(),
      completeOAuthSignInUseCase:
          serviceLocator<account_access_domain.CompleteOAuthSignInUseCase>(),
      cancelOAuthSignInUseCase:
          serviceLocator<account_access_domain.CancelOAuthSignInUseCase>(),
      requestPasswordRecoveryUseCase:
          serviceLocator<
            account_access_domain.RequestPasswordRecoveryUseCase
          >(),
      completePasswordRecoveryUseCase:
          serviceLocator<
            account_access_domain.CompletePasswordRecoveryUseCase
          >(),
    ),
  );

  serviceLocator.registerLazySingleton<
    account_access_presentation.AccountAccessSplashVideoPlayer
  >(
    account_access_presentation.AccountAccessSplashVideoPlayer.new,
    dispose: (
      account_access_presentation.AccountAccessSplashVideoPlayer player,
    ) => player.dispose(),
  );
}

Future<void> initializeAccountAccessSplashVideo({
  required GetIt serviceLocator,
}) async {
  await serviceLocator<
        account_access_presentation.AccountAccessSplashVideoPlayer
      >()
      .initialize();
}
