import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';

void main() {
  test('email existence failures never continue to verification', () {
    for (final result in [
      EmailExistenceCheckResult.failed,
      EmailExistenceCheckResult.invalid,
    ]) {
      expect(
        shouldNavigateToEmailVerification(
          checkResult: result,
          isEmailShouldBeExists: false,
        ),
        isFalse,
      );
      expect(
        shouldNavigateToEmailVerification(
          checkResult: result,
          isEmailShouldBeExists: true,
        ),
        isFalse,
      );
    }
  });

  test('a signup continues only when the email is confirmed unused', () {
    expect(
      shouldNavigateToEmailVerification(
        checkResult: EmailExistenceCheckResult.doesNotExist,
        isEmailShouldBeExists: false,
      ),
      isTrue,
    );
    expect(
      shouldNavigateToEmailVerification(
        checkResult: EmailExistenceCheckResult.exists,
        isEmailShouldBeExists: false,
      ),
      isFalse,
    );
  });

  test('password reset continues only when the email exists', () {
    expect(
      shouldNavigateToEmailVerification(
        checkResult: EmailExistenceCheckResult.exists,
        isEmailShouldBeExists: true,
      ),
      isTrue,
    );
    expect(
      shouldNavigateToEmailVerification(
        checkResult: EmailExistenceCheckResult.doesNotExist,
        isEmailShouldBeExists: true,
      ),
      isFalse,
    );
  });
}
