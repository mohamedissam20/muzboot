import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/text_form_fields/unique_email_form_field/controller/unique_email_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/unique_email_form_field_with_verification_button/controller/handlers/unique_email_form_field_with_verification_button_handler.dart';

void main() {
  test('email existence failures never continue to verification', () {
    for (final result in [
      EmailExistenceCheckResult.failed,
      EmailExistenceCheckResult.invalid,
    ]) {
      expect(
        UniqueEmailFormFieldWithVerificationButtonHandler.isSuccessState(
          checkResult: result,
          isEmailShouldBeExists: false,
        ),
        isFalse,
      );
      expect(
        UniqueEmailFormFieldWithVerificationButtonHandler.isSuccessState(
          checkResult: result,
          isEmailShouldBeExists: true,
        ),
        isFalse,
      );
    }
  });

  test('a signup continues only when the email is confirmed unused', () {
    expect(
      UniqueEmailFormFieldWithVerificationButtonHandler.isSuccessState(
        checkResult: EmailExistenceCheckResult.doesNotExist,
        isEmailShouldBeExists: false,
      ),
      isTrue,
    );
    expect(
      UniqueEmailFormFieldWithVerificationButtonHandler.isSuccessState(
        checkResult: EmailExistenceCheckResult.exists,
        isEmailShouldBeExists: false,
      ),
      isFalse,
    );
  });

  test('password reset continues only when the email exists', () {
    expect(
      UniqueEmailFormFieldWithVerificationButtonHandler.isSuccessState(
        checkResult: EmailExistenceCheckResult.exists,
        isEmailShouldBeExists: true,
      ),
      isTrue,
    );
    expect(
      UniqueEmailFormFieldWithVerificationButtonHandler.isSuccessState(
        checkResult: EmailExistenceCheckResult.doesNotExist,
        isEmailShouldBeExists: true,
      ),
      isFalse,
    );
  });
}
