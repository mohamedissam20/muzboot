import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/cleanup_orphaned_auth_account_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import '../register_cubit.dart';
import '../register_states.dart';

class LoginHandler {
  final RegisterCubit cubit;
  final LoginWithEmailAndPasswordUseCase loginWithEmailAndPasswordUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final CleanupOrphanedAuthAccountUseCase cleanupOrphanedAuthAccountUseCase;
  final PersistRememberMePreferenceUseCase persistRememberMePreferenceUseCase;

  CancelToken? loginCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;
  CancelToken? cleanupAuthAccountCancelToken;

  LoginHandler(
    this.cubit, {
    required this.loginWithEmailAndPasswordUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    required this.cleanupOrphanedAuthAccountUseCase,
    required this.persistRememberMePreferenceUseCase,
  });

  Future<void> login() async {
    if (cubit.isClosed || cubit.state.startLoading) return;

    final emailFormState = cubit.emailFormFieldCubit.formKey.currentState;
    final passwordFormState = cubit.passwordFormFieldCubit.formKey.currentState;
    if (emailFormState == null || passwordFormState == null) return;

    bool areAllFieldsValid = true;
    if (!emailFormState.validate()) {
      cubit.emailFormFieldCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }
    if (!passwordFormState.validate()) {
      cubit.passwordFormFieldCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }
    if (!areAllFieldsValid || cubit.isClosed) return;

    cubit.emit(cubit.state.copyWith(startLoading: true));

    try {
      loginCancelToken?.cancel();
      final CancelToken loginToken = CancelToken();
      loginCancelToken = loginToken;
      final Either<Failure, LoginOrSignUpResultEntity> loginResult =
          await loginWithEmailAndPasswordUseCase.call(
            email: cubit.emailFormFieldCubit.controller.text.trim(),
            password: cubit.passwordFormFieldCubit.controller.text,
            cancelToken: loginToken,
          );

      if (cubit.isClosed) return;

      if (loginResult.isLeft()) {
        final Failure failure = loginResult.swap().getOrElse(
          () => throw StateError('Expected a sign-in failure'),
        );
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }

      final LoginOrSignUpResultEntity loginData = loginResult.getOrElse(
        () => throw StateError('Expected sign-in data'),
      );
      loginToken.cancel();
      if (identical(loginCancelToken, loginToken)) loginCancelToken = null;

      final Either<Failure, UserEntity> userResult = await getUserAfterLogin(
        loginData: loginData,
      );
      if (cubit.isClosed) return;

      if (userResult.isLeft()) {
        final Failure failure = userResult.swap().getOrElse(
          () => throw StateError('Expected a profile loading failure'),
        );
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }

      final UserEntity user = userResult.getOrElse(
        () => throw StateError('Expected a user profile'),
      );

      getLikesCancelToken?.cancel();
      final CancelToken likesToken = CancelToken();
      getLikesCancelToken = likesToken;
      final Either<Failure, List<ProductAddressHeadersEntity>> likesResult =
          await getLikesUseCase.call(
            accessToken: loginData.accessToken,
            userId: loginData.createdId,
            cancelToken: likesToken,
          );

      if (cubit.isClosed) return;

      if (likesResult.isLeft()) {
        final Failure failure = likesResult.swap().getOrElse(
          () => throw StateError('Expected a favorites loading failure'),
        );
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }

      final List<ProductAddressHeadersEntity> likes = likesResult.getOrElse(
        () => throw StateError('Expected favorite data'),
      );
      likesToken.cancel();
      if (identical(getLikesCancelToken, likesToken)) {
        getLikesCancelToken = null;
      }

      final UserDataEntity userData = UserDataEntity(
        userEntity: user.copyWith(id: loginData.createdId),
        likes: likes,
      );
      final bool rememberMe = cubit.state.remindMe;
      final persistenceResult = await persistRememberMePreferenceUseCase.call(
        rememberMe: rememberMe,
        refreshToken: loginData.refreshToken,
      );

      if (cubit.isClosed) {
        await persistRememberMePreferenceUseCase.call(
          rememberMe: false,
          refreshToken: '',
        );
        return;
      }

      final bool canStartSession = rememberMe
          ? persistenceResult.refreshTokenStored ||
                persistenceResult.refreshTokenRemoved
          : persistenceResult.refreshTokenRemoved;
      if (!canStartSession) {
        final String message = persistenceResult.failures.isEmpty
            ? 'The saved sign-in could not be safely updated. Please try again.'
            : persistenceResult.failures.first.message;
        showToast(text: message, state: ToastStates.error);
        return;
      }

      AppConstants.accessToken = loginData.accessToken;
      AppConstants.refreshToken = loginData.refreshToken;

      if (persistenceResult.failures.isNotEmpty ||
          (rememberMe && !persistenceResult.automaticLoginEnabled)) {
        showToast(
          text: rememberMe
              ? 'You are signed in, but automatic sign-in could not be saved.'
              : 'You are signed in, but saved-account cleanup needed recovery.',
          state: ToastStates.warning,
        );
      }

      if (cubit.isClosed) return;
      cubit.emit(
        NavigateToHomeScreen(
          previousState: cubit.state,
          userDataEntity: userData,
        ),
      );
    } catch (error, stackTrace) {
      if (cubit.isClosed) return;
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      showToast(text: failure.message, state: ToastStates.error);
    } finally {
      cancelActiveRequests();
      if (!cubit.isClosed &&
          cubit.state is! NavigateToHomeScreen &&
          cubit.state.startLoading) {
        cubit.emit(cubit.state.copyWith(startLoading: false));
      }
    }
  }

  Future<Either<Failure, UserEntity>> getUserAfterLogin({
    required LoginOrSignUpResultEntity loginData,
  }) async {
    getUserCancelToken?.cancel();
    final CancelToken userToken = CancelToken();
    getUserCancelToken = userToken;
    final Either<Failure, UserEntity> userResult = await getUserUseCase.call(
      userId: loginData.createdId,
      accessToken: loginData.accessToken,
      cancelToken: userToken,
    );

    if (cubit.isClosed) {
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Register screen closed while loading profile'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    if (userResult.isLeft()) {
      final Failure failure = userResult.swap().getOrElse(
        () => throw StateError('Expected a profile loading failure'),
      );
      userToken.cancel();
      if (identical(getUserCancelToken, userToken)) getUserCancelToken = null;

      if (failure is! NotFoundFailure) return Left(failure);

      cleanupAuthAccountCancelToken?.cancel();
      final CancelToken cleanupToken = CancelToken();
      cleanupAuthAccountCancelToken = cleanupToken;
      final Either<Failure, Unit> cleanupResult =
          await cleanupOrphanedAuthAccountUseCase.call(
            accessToken: loginData.accessToken,
            userId: loginData.createdId,
            cancelToken: cleanupToken,
          );

      if (cubit.isClosed) {
        return Left(
          CancelledRequestFailure(
            rawError: StateError(
              'Register screen closed during account cleanup',
            ),
            stackTrace: StackTrace.current,
          ),
        );
      }

      if (cleanupResult.isLeft()) {
        return Left(
          cleanupResult.swap().getOrElse(
            () => throw StateError('Expected an account cleanup failure'),
          ),
        );
      }

      return Left(
        NotFoundFailure(
          message:
              'This account has no profile and was cleaned up. Please create a new account.',
          rawError: failure.rawError,
          stackTrace: failure.stackTrace ?? StackTrace.current,
        ),
      );
    }

    final UserEntity user = userResult.getOrElse(
      () => throw StateError('Expected a user profile'),
    );
    userToken.cancel();
    if (identical(getUserCancelToken, userToken)) getUserCancelToken = null;
    return Right(user);
  }

  void cancelActiveRequests() {
    loginCancelToken?.cancel();
    loginCancelToken = null;
    getUserCancelToken?.cancel();
    getUserCancelToken = null;
    getLikesCancelToken?.cancel();
    getLikesCancelToken = null;
    cleanupAuthAccountCancelToken?.cancel();
    cleanupAuthAccountCancelToken = null;
  }

  void dispose() => cancelActiveRequests();
}
