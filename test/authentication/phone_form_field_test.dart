import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/text_form_fields/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/check_phone_existence_use_case.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const toastChannel = MethodChannel('PonnamKarthik/fluttertoast');

  setUpAll(() {
    ScreenUtil.configure(
      data: const MediaQueryData(size: Size(384, 805)),
      designSize: const Size(384, 805),
      splitScreenMode: false,
      minTextAdapt: false,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, (call) async => true);
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  testWidgets(
    'a stale availability response cannot replace a newer phone verification',
    (tester) async {
      final firstResponse = Completer<Either<Failure, bool>>();
      final secondResponse = Completer<Either<Failure, bool>>();
      final repository = _PhoneRepository(
        responses: [firstResponse, secondResponse],
      );
      final phoneCubit = _phoneCubit(repository);
      final verificationCubit = PhoneFormFieldWithVerificationButtonCubit(
        phoneFormFieldCubit: phoneCubit,
      );
      addTearDown(verificationCubit.close);

      await tester.pumpWidget(_testForm(phoneCubit));

      phoneCubit.controller.text = '01089756212';
      final firstAttempt = verificationCubit.verifyPhone();
      expect(
        verificationCubit.state.phoneVerificationStatus,
        PhoneVerificationStatus.verifying,
      );

      phoneCubit.controller.text = '01112345678';
      expect(
        repository.requestTokens.first.isCancelled,
        isTrue,
        reason: 'Editing the phone number should cancel its pending check',
      );

      final secondAttempt = verificationCubit.verifyPhone();
      firstResponse.complete(right(false));
      await firstAttempt;
      expect(
        verificationCubit.state.phoneVerificationStatus,
        PhoneVerificationStatus.verifying,
        reason: 'The first response must not unlock the newer verification',
      );

      secondResponse.complete(right(false));
      await secondAttempt;
      expect(verificationCubit.state, isA<VerifyPhoneState>());
      expect(repository.checkedPhones, ['+201089756212', '+201112345678']);
    },
  );

  testWidgets('an already registered number is rejected before OTP routing', (
    tester,
  ) async {
    final repository = _PhoneRepository(exists: true);
    final phoneCubit = _phoneCubit(repository);
    final verificationCubit = PhoneFormFieldWithVerificationButtonCubit(
      phoneFormFieldCubit: phoneCubit,
    );
    addTearDown(verificationCubit.close);

    await tester.pumpWidget(_testForm(phoneCubit));
    phoneCubit.controller.text = '01089756212';

    await verificationCubit.verifyPhone();

    expect(phoneCubit.isExistsPhone, isTrue);
    expect(
      verificationCubit.state.phoneVerificationStatus,
      PhoneVerificationStatus.notVerified,
    );
    expect(repository.checkedPhones, ['+201089756212']);
  });

  testWidgets(
    'a phone existence network failure never opens OTP verification',
    (tester) async {
      final repository = _PhoneRepository(
        checkResult: Left(const UnknownFailure(message: 'Network unavailable')),
      );
      final phoneCubit = _phoneCubit(repository);
      final verificationCubit = PhoneFormFieldWithVerificationButtonCubit(
        phoneFormFieldCubit: phoneCubit,
      );
      addTearDown(verificationCubit.close);

      await tester.pumpWidget(_testForm(phoneCubit));
      phoneCubit.controller.text = '01089756212';

      await verificationCubit.verifyPhone();
      // fluttertoast keeps a five-second timer alive even with the method
      // channel mocked, so elapse it before the widget test is torn down.
      await tester.pump(const Duration(seconds: 5));

      expect(repository.checkedPhones, ['+201089756212']);
      expect(verificationCubit.state, isNot(isA<VerifyPhoneState>()));
      expect(
        verificationCubit.state.phoneVerificationStatus,
        PhoneVerificationStatus.notVerified,
      );
    },
  );
}

PhoneFormFieldCubit _phoneCubit(_PhoneRepository repository) =>
    PhoneFormFieldCubit(
      checkPhoneExistenceUseCase: CheckPhoneExistenceUseCase(
        repoAbstraction: repository,
      ),
    );

Widget _testForm(PhoneFormFieldCubit phoneCubit) => MaterialApp(
  home: Scaffold(
    body: Form(
      key: phoneCubit.formKey,
      child: TextFormField(
        controller: phoneCubit.controller,
        validator: (value) {
          if (!phoneCubit.isValidPhoneNumber(countryCode: 'EG')) {
            return 'Invalid number';
          }
          if (phoneCubit.isExistsPhone == true) return 'Already registered';
          return null;
        },
      ),
    ),
  ),
);

class _PhoneRepository
    implements PhoneCheckAndSendVerificationRepositoryAbstraction {
  _PhoneRepository({
    this.exists = false,
    this.responses = const [],
    this.checkResult,
  });

  final bool exists;
  final List<Completer<Either<Failure, bool>>> responses;
  final Either<Failure, bool>? checkResult;
  final List<String> checkedPhones = [];
  final List<CancelToken> requestTokens = [];

  @override
  Future<Either<Failure, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) {
    checkedPhones.add(fullPhoneNumberWithPlusAndCountryKey);
    requestTokens.add(cancelToken);
    if (checkedPhones.length <= responses.length) {
      return responses[checkedPhones.length - 1].future;
    }
    return Future.value(checkResult ?? right(exists));
  }

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => right('000000');
}
