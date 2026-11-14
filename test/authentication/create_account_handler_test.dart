import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_location_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_result_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/persist_remember_me_preference_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_states.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/create_account_screen.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import 'package:shopping/user/core/text_form_fields/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'register_test_fixture.dart';

void main() {
  late String? originalAccessToken;
  late String? originalRefreshToken;

  setUp(() {
    originalAccessToken = AppConstants.accessToken;
    originalRefreshToken = AppConstants.refreshToken;
  });

  tearDown(() {
    AppConstants.accessToken = originalAccessToken;
    AppConstants.refreshToken = originalRefreshToken;
  });

  testWidgets('valid submission creates account then persists its session', (
    tester,
  ) async {
    final Harness harness = createHarness();
    await mountForms(tester, harness.cubit);
    addTearDown(harness.cubit.close);

    await harness.cubit.nextButton(email: 'ada@example.com');

    expect(harness.repository.calls, 1);
    expect(harness.repository.user?.firstname, 'Ada');
    expect(harness.repository.user?.lastname, 'Lovelace');
    expect(harness.repository.user?.phone, '+201234567890');
    expect(harness.repository.user?.lat, 29.3);
    expect(harness.repository.user?.lng, 30.8);
    expect(harness.repository.user?.writtenLocation, 'Fayoum, Egypt');
    expect(harness.repository.password, 'safe-password');
    expect(harness.sessionRepository.calls.single.rememberMe, isFalse);
    expect(
      harness.sessionRepository.calls.single.refreshToken,
      createdAccount.refreshToken,
    );
    expect(harness.cubit.state, isA<SuccessCreation>());
    final SuccessCreation success = harness.cubit.state as SuccessCreation;
    expect(success.userDataEntity.userEntity.id, 'created-user');
    expect(
      success.userDataEntity.userEntity.image,
      'https://image.test/avatar',
    );
  });

  testWidgets(
    'unverified phone blocks account creation even if forms are valid',
    (tester) async {
      final Harness harness = createHarness(verifiedPhone: false);
      await mountForms(tester, harness.cubit);
      addTearDown(harness.cubit.close);

      await harness.cubit.nextButton(email: 'ada@example.com');

      expect(harness.repository.calls, 0);
      expect(harness.cubit.state.isValidPhone, isFalse);
    },
  );

  testWidgets('invalid required form fields prevent the repository call', (
    tester,
  ) async {
    final Harness harness = createHarness();
    harness.cubit.firstNameCubit.controller.text = '   ';
    await mountForms(tester, harness.cubit);
    addTearDown(harness.cubit.close);

    await harness.cubit.nextButton(email: 'ada@example.com');

    expect(harness.repository.calls, 0);
  });

  testWidgets('missing country, city, and location block account creation', (
    tester,
  ) async {
    final Harness harness = createHarness();
    harness.cubit.selectedCountry = null;
    harness.cubit.selectedCity = null;
    harness.cubit.cancelSelectedLocation();
    await mountForms(tester, harness.cubit);
    addTearDown(harness.cubit.close);

    await harness.cubit.nextButton(email: 'ada@example.com');

    expect(harness.repository.calls, 0);
    expect(harness.cubit.state.isValidCountry, isFalse);
    expect(harness.cubit.state.isValidCity, isFalse);
    expect(harness.cubit.state.isVerifiedLocation, isFalse);
  });

  testWidgets('accepts a non-empty written location when map is skipped', (
    tester,
  ) async {
    final Harness harness = createHarness();
    harness.cubit.cancelSelectedLocation();
    harness.cubit.togglePreferToRight();
    harness.cubit.locationCubit.controller.text = 'Fayoum, Egypt';
    await mountForms(tester, harness.cubit);
    addTearDown(harness.cubit.close);

    await harness.cubit.nextButton(email: 'ada@example.com');

    expect(harness.repository.calls, 1);
    expect(harness.repository.user?.lat, isNull);
    expect(harness.repository.user?.lng, isNull);
    expect(harness.repository.user?.writtenLocation, 'Fayoum, Egypt');
  });

  testWidgets('creation failure does not persist a session', (tester) async {
    mockToastMethodChannel();
    final UnknownFailure creationFailure = UnknownFailure(
      message: 'account creation failed',
    );
    final Harness harness = createHarness(
      response: Future<Either<Failure, CreateAccountResultEntity>>.value(
        Left(creationFailure),
      ),
    );
    await mountForms(tester, harness.cubit);
    addTearDown(harness.cubit.close);

    await harness.cubit.nextButton(email: 'ada@example.com');

    expect(harness.sessionRepository.calls, isEmpty);
    expect(harness.cubit.state, isNot(isA<SuccessCreation>()));
    expect(harness.cubit.state.startLoading, isFalse);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('allows retry after account creation fails', (tester) async {
    mockToastMethodChannel();
    final Harness harness = createHarness(
      response: Future<Either<Failure, CreateAccountResultEntity>>.value(
        Left(UnknownFailure(message: 'temporary creation failure')),
      ),
    );
    await mountForms(tester, harness.cubit);
    addTearDown(harness.cubit.close);

    await harness.cubit.nextButton(email: 'ada@example.com');
    expect(harness.repository.calls, 1);
    expect(harness.cubit.state.startLoading, isFalse);
    await tester.pump(const Duration(seconds: 5));

    harness.repository.response =
        Future<Either<Failure, CreateAccountResultEntity>>.value(
          Right(createdAccount),
        );
    await harness.cubit.nextButton(email: 'ada@example.com');

    expect(harness.repository.calls, 2);
    expect(harness.sessionRepository.calls, hasLength(1));
    expect(harness.cubit.state, isA<SuccessCreation>());
  });

  testWidgets('session persistence failure does not emit account success', (
    tester,
  ) async {
    mockToastMethodChannel();
    final UnknownFailure sessionFailure = UnknownFailure(
      message: 'session storage failed',
    );
    final Harness harness = createHarness();
    harness.sessionRepository.persistCall =
        ({required bool rememberMe, required String refreshToken}) async =>
            Left(sessionFailure);
    await mountForms(tester, harness.cubit);
    addTearDown(harness.cubit.close);

    await harness.cubit.nextButton(email: 'ada@example.com');

    expect(harness.repository.calls, 1);
    expect(harness.sessionRepository.calls, hasLength(1));
    expect(harness.cubit.state, isNot(isA<SuccessCreation>()));
    expect(harness.cubit.state.startLoading, isFalse);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('thrown session persistence errors become a failed workflow', (
    tester,
  ) async {
    mockToastMethodChannel();
    final Harness harness = createHarness();
    harness.sessionRepository.persistCall =
        ({required bool rememberMe, required String refreshToken}) async =>
            throw StateError('fake session storage exception');
    await mountForms(tester, harness.cubit);
    addTearDown(harness.cubit.close);

    await harness.cubit.nextButton(email: 'ada@example.com');

    expect(harness.repository.calls, 1);
    expect(harness.sessionRepository.calls, hasLength(1));
    expect(harness.cubit.state, isNot(isA<SuccessCreation>()));
    expect(harness.cubit.state.startLoading, isFalse);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('duplicate submissions share one in-flight account request', (
    tester,
  ) async {
    final Completer<Either<Failure, CreateAccountResultEntity>> pending =
        Completer<Either<Failure, CreateAccountResultEntity>>();
    final Harness harness = createHarness(response: pending.future);
    await mountForms(tester, harness.cubit);
    addTearDown(harness.cubit.close);

    final Future<void> firstSubmission = harness.cubit.nextButton(
      email: 'ada@example.com',
    );
    expect(harness.repository.calls, 1);
    final Future<void> duplicateSubmission = harness.cubit.nextButton(
      email: 'ada@example.com',
    );
    expect(harness.repository.calls, 1);

    pending.complete(Right(createdAccount));
    await Future.wait([firstSubmission, duplicateSubmission]);

    expect(harness.repository.calls, 1);
    expect(harness.sessionRepository.calls, hasLength(1));
  });

  testWidgets(
    'disposing the active workflow cancels creation and skips session writes',
    (tester) async {
      final Completer<Either<Failure, CreateAccountResultEntity>> pending =
          Completer<Either<Failure, CreateAccountResultEntity>>();
      final Harness harness = createHarness(response: pending.future);
      await mountForms(tester, harness.cubit);

      final Future<void> submission = harness.cubit.nextButton(
        email: 'ada@example.com',
      );
      final CancelToken? token =
          harness.cubit.createAccountHandler.cancelCreationToken;
      expect(token, isNotNull);

      await tester.pumpWidget(const SizedBox.shrink());
      harness.cubit.createAccountHandler.dispose();
      expect(token!.isCancelled, isTrue);
      pending.complete(Right(createdAccount));
      await submission;
      expect(harness.sessionRepository.calls, isEmpty);
    },
  );

  testWidgets(
    'real screen stays usable on a narrow dark viewport and reports success',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final Harness harness = createHarness();
      addTearDown(harness.cubit.close);
      final SemanticsHandle semanticsHandle = tester.ensureSemantics();
      UserDataEntity? createdUserData;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (BuildContext context, Widget? child) => MaterialApp(
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xff4b7555),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(320, 640),
                devicePixelRatio: 1,
                textScaler: const TextScaler.linear(1.2),
                disableAnimations: true,
              ),
              child: BlocProvider.value(
                value: harness.cubit,
                child: CreateAccountScreen(
                  email: 'ada@example.com',
                  onSelectLocation: (BuildContext context) async => null,
                  onSuccess: (UserDataEntity userDataEntity) {
                    createdUserData = userDataEntity;
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(tester.takeException(), isNull);
      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      final Finder nextText = find.text('Next');
      await tester.ensureVisible(nextText);
      expect(tester.getSemantics(nextText), isNotNull);

      await tester.tap(nextText);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(createdUserData?.userEntity.id, 'created-user');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      semanticsHandle.dispose();
    },
  );
}

const createdAccount = CreateAccountResultEntity(
  accessToken: 'created-access-token',
  refreshToken: 'created-refresh-token',
  createdId: 'created-user',
  imageUrl: 'https://image.test/avatar',
);

Harness createHarness({
  bool verifiedPhone = true,
  Future<Either<Failure, CreateAccountResultEntity>>? response,
}) {
  final FakeCreateAccountRepository repository = FakeCreateAccountRepository(
    response: response,
  );
  final NameFormFieldCubit firstNameCubit = NameFormFieldCubit()
    ..controller.text = ' Ada ';
  final NameFormFieldCubit lastNameCubit = NameFormFieldCubit()
    ..controller.text = ' Lovelace ';
  final PasswordFormFieldCubit passwordCubit = PasswordFormFieldCubit()
    ..controller.text = 'safe-password';
  final PasswordFormFieldCubit confirmPasswordCubit = PasswordFormFieldCubit()
    ..controller.text = 'safe-password';
  final PhoneFormFieldCubit phoneFieldCubit = PhoneFormFieldCubit(
    checkPhoneAvailability:
        ({
          required fullPhoneNumberWithPlusAndCountryKey,
          required CancelToken cancelToken,
        }) async => const Right(false),
  )..theCompletePhoneNumber = '+201234567890';
  final PhoneFormFieldWithVerificationButtonCubit phoneCubit =
      PhoneFormFieldWithVerificationButtonCubit(
        phoneFormFieldCubit: phoneFieldCubit,
      );
  if (verifiedPhone) {
    phoneCubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.verified,
      disablePhoneVerificationButton: true,
    );
  }

  final FakeRegisterRepository sessionRepository = FakeRegisterRepository();
  final CreateAccountCubit cubit = CreateAccountCubit(
    createAccountUseCase: CreateAccountUseCase(
      repositoryAbstraction: repository,
    ),
    firstNameCubit: firstNameCubit,
    lastNameCubit: lastNameCubit,
    passwordCubit: passwordCubit,
    confirmPasswordCubit: confirmPasswordCubit,
    phoneFormFieldWithVerificationButtonCubit: phoneCubit,
    locationCubit: LocationFormFieldCubit(),
    persistRememberMePreferenceUseCase: PersistRememberMePreferenceUseCase(
      repositoryAbstraction: sessionRepository,
    ),
  );
  cubit.selectCountry(country: 'Egypt');
  cubit.selectCity(city: 'Fayoum');
  cubit.selectLocation(
    location: const CreateAccountLocationEntity(
      latitude: 29.3,
      longitude: 30.8,
      displayName: 'Fayoum, Egypt',
    ),
  );
  return Harness(cubit, repository, sessionRepository);
}

Future<void> mountForms(WidgetTester tester, CreateAccountCubit cubit) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (BuildContext context, Widget? child) => MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              Form(
                key: cubit.firstNameCubit.formKey,
                child: TextFormField(
                  controller: cubit.firstNameCubit.controller,
                  validator: (value) =>
                      value?.trim().isNotEmpty == true ? null : 'required',
                ),
              ),
              Form(
                key: cubit.lastNameCubit.formKey,
                child: TextFormField(
                  controller: cubit.lastNameCubit.controller,
                  validator: (value) =>
                      value?.trim().isNotEmpty == true ? null : 'required',
                ),
              ),
              Form(
                key: cubit.passwordCubit.formKey,
                child: TextFormField(
                  controller: cubit.passwordCubit.controller,
                  validator: (value) =>
                      (value?.length ?? 0) >= 6 ? null : 'too short',
                ),
              ),
              Form(
                key: cubit.confirmPasswordCubit.formKey,
                child: TextFormField(
                  controller: cubit.confirmPasswordCubit.controller,
                  validator: (value) =>
                      value == cubit.passwordCubit.controller.text
                      ? null
                      : 'does not match',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void mockToastMethodChannel() {
  const MethodChannel toastMethodChannel = MethodChannel(
    'PonnamKarthik/fluttertoast',
  );
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        toastMethodChannel,
        (MethodCall call) async => true,
      );
  addTearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastMethodChannel, null);
  });
}

class Harness {
  const Harness(this.cubit, this.repository, this.sessionRepository);

  final CreateAccountCubit cubit;
  final FakeCreateAccountRepository repository;
  final FakeRegisterRepository sessionRepository;
}

class FakeCreateAccountRepository
    implements CreateAccountRepositoryAbstraction {
  FakeCreateAccountRepository({this.response});

  Future<Either<Failure, CreateAccountResultEntity>>? response;
  int calls = 0;
  UserEntity? user;
  String? password;
  CancelToken? cancelToken;

  @override
  Future<Either<Failure, CreateAccountResultEntity>> createAccount({
    required UserEntity user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) {
    calls++;
    this.user = user;
    this.password = password;
    this.cancelToken = cancelToken;
    return response ?? Future.value(Right(createdAccount));
  }
}
