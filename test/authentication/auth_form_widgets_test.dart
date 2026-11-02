import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/email/email_form_field.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/name/name_form_field.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/core/text_form_fields/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/check_phone_existence_use_case.dart';

void main() {
  testWidgets(
    'login email field validates input and accepts surrounding spaces',
    (tester) async {
      final emailCubit = EmailFormFieldCubit();
      addTearDown(emailCubit.close);

      await tester.pumpWidget(
        _testApp(
          EmailFormField(
            cubit: emailCubit,
            isEnabled: true,
            labelText: 'Email',
          ),
        ),
      );

      expect(emailCubit.formKey.currentState!.validate(), isFalse);
      emailCubit.controller.text = 'not-an-email';
      expect(emailCubit.formKey.currentState!.validate(), isFalse);
      emailCubit.controller.text = ' person@example.test ';
      expect(emailCubit.formKey.currentState!.validate(), isTrue);
    },
  );

  testWidgets('password field enforces minimum length and can show its value', (
    tester,
  ) async {
    final passwordCubit = PasswordFormFieldCubit();
    addTearDown(passwordCubit.close);

    await tester.pumpWidget(
      _testApp(
        PasswordFormField(
          cubit: passwordCubit,
          isEnabled: true,
          isConfirmPassword: false,
          hasLabel: true,
        ),
      ),
    );

    expect(passwordCubit.formKey.currentState!.validate(), isFalse);
    passwordCubit.controller.text = '12345';
    expect(passwordCubit.formKey.currentState!.validate(), isFalse);
    passwordCubit.controller.text = '123456';
    expect(passwordCubit.formKey.currentState!.validate(), isTrue);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).obscureText,
      isTrue,
    );

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).obscureText,
      isFalse,
    );
  });

  testWidgets('confirm password requires an exact match', (tester) async {
    final confirmCubit = PasswordFormFieldCubit();
    final passwordController = TextEditingController(text: 'correct horse');
    addTearDown(confirmCubit.close);
    addTearDown(passwordController.dispose);

    await tester.pumpWidget(
      _testApp(
        PasswordFormField(
          cubit: confirmCubit,
          isEnabled: true,
          isConfirmPassword: true,
          hasLabel: true,
          matchWithController: passwordController,
        ),
      ),
    );

    confirmCubit.controller.text = 'correct-horse';
    expect(confirmCubit.formKey.currentState!.validate(), isFalse);
    confirmCubit.controller.text = 'correct horse';
    expect(confirmCubit.formKey.currentState!.validate(), isTrue);
  });

  testWidgets(
    'registration name field rejects blank and whitespace-only input',
    (tester) async {
      final nameCubit = NameFormFieldCubit();
      addTearDown(nameCubit.close);

      await tester.pumpWidget(
        _testApp(
          NameFormField(
            cubit: nameCubit,
            isEnabled: true,
            fieldLabel: 'firstname',
          ),
        ),
      );

      expect(nameCubit.formKey.currentState!.validate(), isFalse);
      nameCubit.controller.text = '   ';
      expect(nameCubit.formKey.currentState!.validate(), isFalse);
      nameCubit.controller.text = 'Mona';
      expect(nameCubit.formKey.currentState!.validate(), isTrue);
    },
  );

  test(
    'Egyptian mobile numbers require a supported prefix and 11 digits',
    () async {
      final phoneCubit = PhoneFormFieldCubit(
        checkPhoneExistenceUseCase: CheckPhoneExistenceUseCase(
          repoAbstraction: _NoOpPhoneRepository(),
        ),
      );
      addTearDown(phoneCubit.close);

      for (final number in [
        '01012345678',
        '01112345678',
        '01212345678',
        '01512345678',
      ]) {
        phoneCubit.controller.text = number;
        expect(phoneCubit.isValidPhoneNumber(countryCode: 'EG'), isTrue);
      }

      for (final number in ['01612345678', '0101234567', '010123456789']) {
        phoneCubit.controller.text = number;
        expect(phoneCubit.isValidPhoneNumber(countryCode: 'EG'), isFalse);
      }
    },
  );
}

Widget _testApp(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(384, 805),
    builder: (_, _) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
}

class _NoOpPhoneRepository
    implements PhoneCheckAndSendVerificationRepositoryAbstraction {
  @override
  Future<Either<Failure, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => right(false);

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => right('000000');
}
