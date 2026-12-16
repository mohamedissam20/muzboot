import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/modules/authentication/controller/authentication_cubit.dart';
import 'package:shopping/user/modules/authentication/core/dependency_injection/authentication_dependency_injection.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_routes.dart';
import 'package:shopping/user/modules/authentication/data/data_source/local/authentication_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/authentication/data/data_source/remote/authentication_remote_data_source_abstraction.dart';
import 'package:shopping/user/modules/authentication/data/repository_implementation/authentication_repository_implementation.dart';
import 'package:shopping/user/modules/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/get_authentication_startup_resolution_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_anonymously_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_up_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/screen/register_screen.dart';
import 'package:shopping/user/modules/authentication/features/remember_me/controller/remember_me_cubit.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/controller/reset_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/splash/controller/splash_cubit.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_cubit.dart';

import 'authentication_presentation_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('registers the Authentication module as a standalone DI unit', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final GetIt serviceLocator = GetIt.asNewInstance();
    serviceLocator.registerSingleton<CacheHelper>(
      CacheHelper(sharedPreferences: preferences),
    );
    serviceLocator.registerSingleton<SecureStorageHelper>(
      SecureStorageHelper(flutterSecureStorage: FlutterSecureStorage()),
    );
    final Dio dio = Dio();
    serviceLocator.registerSingleton<DioHelper>(DioHelper(dio: dio));
    serviceLocator.registerFactory<EmailFormFieldCubit>(
      EmailFormFieldCubit.new,
    );
    serviceLocator.registerFactory<PasswordFormFieldCubit>(
      PasswordFormFieldCubit.new,
    );

    registerAuthenticationFeatureDependencies(serviceLocator: serviceLocator);

    final AuthenticationCubit firstAuthenticationCubit =
        serviceLocator<AuthenticationCubit>();
    final AuthenticationCubit secondAuthenticationCubit =
        serviceLocator<AuthenticationCubit>();
    expect(firstAuthenticationCubit, isNot(same(secondAuthenticationCubit)));
    expect(
      serviceLocator<AuthenticationLocalDataSourceAbstraction>(),
      isNotNull,
    );
    expect(
      serviceLocator<AuthenticationRemoteDataSourceAbstraction>(),
      isNotNull,
    );
    expect(
      serviceLocator<AuthenticationRepositoryAbstraction>(),
      isA<AuthenticationRepositoryImplementation>(),
    );
    expect(
      serviceLocator<GetAuthenticationStartupResolutionUseCase>(),
      isNotNull,
    );
    expect(serviceLocator.isRegistered<RegisterCubit>(), isTrue);
    expect(serviceLocator.isRegistered<ForgetPasswordCubit>(), isTrue);
    expect(serviceLocator.isRegistered<RememberMeCubit>(), isTrue);
    expect(serviceLocator.isRegistered<ResetPasswordCubit>(), isTrue);
    expect(serviceLocator.isRegistered<SplashCubit>(), isTrue);
    expect(serviceLocator.isRegistered<VerifyOtpCubit>(), isTrue);
    expect(serviceLocator.isRegistered<CacheHelper>(), isTrue);
    expect(serviceLocator.isRegistered<DioHelper>(), isTrue);

    await firstAuthenticationCubit.close();
    await secondAuthenticationCubit.close();
    await serviceLocator<RegisterCubit>().close();
    await serviceLocator.reset();
    dio.close(force: true);
  });

  testWidgets(
    'creates the shell Cubit through the host locator and closes it when leaving',
    (WidgetTester tester) async {
      final GetIt serviceLocator = GetIt.asNewInstance();
      bool authenticationCubitWasClosed = false;
      final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
      final AppNavigatorObserver rootNavigatorObserver = AppNavigatorObserver();
      late RegisterCubit registerCubit;
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      serviceLocator.registerFactory<AuthenticationCubit>(
        () => LifecycleAuthenticationCubit(
          onClosed: () => authenticationCubitWasClosed = true,
        ),
      );
      serviceLocator.registerFactory<EmailFormFieldCubit>(
        EmailFormFieldCubit.new,
      );
      serviceLocator.registerFactory<PasswordFormFieldCubit>(
        PasswordFormFieldCubit.new,
      );
      serviceLocator.registerFactory<RegisterCubit>(() {
        registerCubit = RegisterCubit(
          emailCubit: serviceLocator<EmailFormFieldCubit>(),
          passwordCubit: serviceLocator<PasswordFormFieldCubit>(),
          signUpEmailCubit: serviceLocator<EmailFormFieldCubit>(),
          signUpPasswordCubit: serviceLocator<PasswordFormFieldCubit>(),
          confirmPasswordCubit: serviceLocator<PasswordFormFieldCubit>(),
          signInWithEmailAndPasswordUseCase: SignInWithEmailAndPasswordUseCase(
            authenticationRepositoryAbstraction: repository,
          ),
          signUpWithEmailAndPasswordUseCase: SignUpWithEmailAndPasswordUseCase(
            authenticationRepositoryAbstraction: repository,
          ),
          signInAnonymouslyUseCase: SignInAnonymouslyUseCase(
            authenticationRepositoryAbstraction: repository,
          ),
        );
        return registerCubit;
      });

      final GoRouter router = GoRouter(
        initialLocation: AuthenticationRoutePaths.registerScreen,
        navigatorKey: rootNavigatorKey,
        observers: <NavigatorObserver>[rootNavigatorObserver],
        routes: [
          AuthenticationRoutes.shell(
            serviceLocator: serviceLocator,
            rootNavigatorKey: rootNavigatorKey,
            rootNavigatorObserver: rootNavigatorObserver,
          ),
          GoRoute(
            path: '/outside-authentication',
            builder: (BuildContext context, GoRouterState state) =>
                const Text('Outside Authentication'),
          ),
        ],
      );
      addTearDown(() async {
        router.dispose();
        await serviceLocator.reset();
        if (!registerCubit.isClosed) await registerCubit.close();
      });

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (BuildContext context, Widget? child) =>
              MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(find.byType(RegisterScreen), findsOneWidget);
      final BuildContext registerContext = tester.element(
        find.byType(RegisterScreen),
      );
      final AuthenticationCubit authenticationCubit =
          BlocProvider.of<AuthenticationCubit>(registerContext);
      expect(authenticationCubit, isA<LifecycleAuthenticationCubit>());

      router.go('/outside-authentication');
      await tester.pumpAndSettle();

      expect(find.text('Outside Authentication'), findsOneWidget);
      expect(authenticationCubitWasClosed, isTrue);
      expect(authenticationCubit.isClosed, isTrue);
      expect(registerCubit.isClosed, isTrue);
    },
  );
}

class LifecycleAuthenticationCubit extends AuthenticationCubit {
  final VoidCallback onClosed;

  LifecycleAuthenticationCubit({required this.onClosed});

  @override
  Future<void> close() async {
    onClosed();
    await super.close();
  }
}
