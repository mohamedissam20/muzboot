import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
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
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import 'package:shopping/user/core/text_form_fields/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'register_test_fixture.dart';

void main() {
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

      harness.cubit.createAccountHandler.dispose();
      expect(token!.isCancelled, isTrue);
      pending.complete(Right(createdAccount));
      await submission;
      expect(harness.sessionRepository.calls, isEmpty);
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
    MaterialApp(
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
  );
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

  final Future<Either<Failure, CreateAccountResultEntity>>? response;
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
