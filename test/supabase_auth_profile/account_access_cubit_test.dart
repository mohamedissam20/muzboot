import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/domain/domain.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';

import 'test_doubles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AccountAccessCubit', () {
    test('switches between login, create-account, and phone modes', () async {
      final AccountAccessCubitFixture fixture = AccountAccessCubitFixture();

      expect(fixture.cubit.state.isCreatingAccount, isFalse);
      expect(fixture.cubit.state.isPhoneMode, isFalse);

      fixture.cubit.setPhoneMode(value: true);
      expect(fixture.cubit.state.isPhoneMode, isTrue);

      fixture.cubit.setCreatingAccount(value: true);
      expect(fixture.cubit.state.isCreatingAccount, isTrue);
      expect(fixture.cubit.state.isPhoneMode, isFalse);

      fixture.cubit.setCreatingAccount(value: false);
      expect(fixture.cubit.state.isCreatingAccount, isFalse);

      await fixture.close();
    });

    test('loads a remembered email once when calls overlap', () async {
      final AccountAccessCubitFixture fixture = AccountAccessCubitFixture();
      fixture.accountRepository.rememberedEmailResult = const Right(
        'saved@example.invalid',
      );

      final Future<void> firstLoad = fixture.cubit.loadRememberedEmail();
      final Future<void> secondLoad = fixture.cubit.loadRememberedEmail();
      await Future.wait(<Future<void>>[firstLoad, secondLoad]);

      expect(
        fixture.emailFormFieldCubit.controller.text,
        'saved@example.invalid',
      );
      expect(fixture.cubit.state.isRememberingEmail, isTrue);
      expect(
        fixture.accountRepository.events
            .where((String event) => event == 'loadRememberedEmail')
            .length,
        1,
      );

      await fixture.close();
    });

    test('closes its field cubits and callback subscription', () async {
      final AccountAccessCubitFixture fixture = AccountAccessCubitFixture();

      await fixture.close();

      expect(fixture.cubit.isClosed, isTrue);
      expect(fixture.emailFormFieldCubit.isClosed, isTrue);
      expect(fixture.passwordFormFieldCubit.isClosed, isTrue);
      expect(fixture.confirmPasswordFormFieldCubit.isClosed, isTrue);
      expect(fixture.recoveryPasswordFormFieldCubit.isClosed, isTrue);
      expect(fixture.callbackDataSource.controller.hasListener, isFalse);
    });
  });
}

class AccountAccessCubitFixture {
  late final FakeAccountAccessRepository accountRepository;
  late final FakeSupabaseSessionRepository sessionRepository;
  late final FakeUserProfileRepository profileRepository;
  late final FakeOAuthCallbackDataSource callbackDataSource;
  late final EmailFormFieldCubit emailFormFieldCubit;
  late final PasswordFormFieldCubit passwordFormFieldCubit;
  late final PasswordFormFieldCubit confirmPasswordFormFieldCubit;
  late final PasswordFormFieldCubit recoveryPasswordFormFieldCubit;
  late final AccountAccessCubit cubit;

  AccountAccessCubitFixture() {
    accountRepository = FakeAccountAccessRepository();
    sessionRepository = FakeSupabaseSessionRepository();
    profileRepository = FakeUserProfileRepository();
    callbackDataSource = FakeOAuthCallbackDataSource();
    emailFormFieldCubit = EmailFormFieldCubit();
    passwordFormFieldCubit = PasswordFormFieldCubit();
    confirmPasswordFormFieldCubit = PasswordFormFieldCubit();
    recoveryPasswordFormFieldCubit = PasswordFormFieldCubit();

    cubit = AccountAccessCubit(
      oauthCallbackDataSource: callbackDataSource,
      configuration: const SupabaseRestConfiguration(
        projectUrl: 'https://auth.example.invalid',
        publishableKey: 'test-publishable-key',
      ),
      loadRememberedEmailUseCase: LoadRememberedEmailUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      ),
      saveRememberedEmailUseCase: SaveRememberedEmailUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      ),
      emailFormFieldCubit: emailFormFieldCubit,
      passwordFormFieldCubit: passwordFormFieldCubit,
      confirmPasswordFormFieldCubit: confirmPasswordFormFieldCubit,
      recoveryPasswordFormFieldCubit: recoveryPasswordFormFieldCubit,
      signUpWithEmailUseCase: SignUpWithEmailUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      ),
      requestPhoneOtpUseCase: RequestPhoneOtpUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      ),
      signInWithEmailPasswordUseCase: SignInWithEmailPasswordUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
        supabaseSessionRepositoryAbstraction: sessionRepository,
        userProfileRepositoryAbstraction: profileRepository,
      ),
      verifyAccountCodeUseCase: VerifyAccountCodeUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
        supabaseSessionRepositoryAbstraction: sessionRepository,
        userProfileRepositoryAbstraction: profileRepository,
      ),
      resendVerificationCodeUseCase: ResendVerificationCodeUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      ),
      restoreAccountAccessUseCase: RestoreAccountAccessUseCase(
        supabaseSessionRepositoryAbstraction: sessionRepository,
        userProfileRepositoryAbstraction: profileRepository,
      ),
      signOutAccountUseCase: SignOutAccountUseCase(
        supabaseSessionRepositoryAbstraction: sessionRepository,
      ),
      startOAuthSignInUseCase: StartOAuthSignInUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      ),
      completeOAuthSignInUseCase: CompleteOAuthSignInUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
        supabaseSessionRepositoryAbstraction: sessionRepository,
        userProfileRepositoryAbstraction: profileRepository,
      ),
      cancelOAuthSignInUseCase: CancelOAuthSignInUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      ),
      requestPasswordRecoveryUseCase: RequestPasswordRecoveryUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
      ),
      completePasswordRecoveryUseCase: CompletePasswordRecoveryUseCase(
        accountAccessRepositoryAbstraction: accountRepository,
        supabaseSessionRepositoryAbstraction: sessionRepository,
        userProfileRepositoryAbstraction: profileRepository,
      ),
    );
  }

  Future<void> close() async {
    await cubit.close();
    await callbackDataSource.controller.close();
  }
}

class FakeOAuthCallbackDataSource implements OAuthCallbackStreamAbstraction {
  final StreamController<Uri> controller = StreamController<Uri>.broadcast();

  @override
  Stream<Uri> get callbackLinks => controller.stream;

  @override
  Future<Either<Failure, Uri?>> getInitialCallbackLink() async =>
      const Right(null);
}
