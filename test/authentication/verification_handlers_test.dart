import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/use_cases/send_email_verification_use_case.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/check_email/controller/check_email_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/check_email/controller/check_email_states.dart'
    as email_states;
import 'package:shopping/user/features/check_phone_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_states.dart'
    as phone_states;

final List<String> verificationToastMessages = <String>[];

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
        .setMockMethodCallHandler(toastChannel, (MethodCall call) async {
          final Object? arguments = call.arguments;
          if (arguments is Map<Object?, Object?> &&
              arguments['msg'] is String) {
            verificationToastMessages.add(arguments['msg']! as String);
          }
          return true;
        });
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  setUp(() {
    AppConstants.verifiedEmailTimes.clear();
    AppConstants.verifiedPhoneTimes.clear();
    verificationToastMessages.clear();
  });

  group('email verification handler', () {
    test(
      'success stores the challenge and starts the resend cooldown',
      () async {
        final repository = EmailRepositoryFake();
        final cubit = CheckMailCubit(
          sendEmailVerificationUseCase: SendEmailVerificationUseCase(
            repoAbstraction: repository,
          ),
        );
        addTearDown(cubit.close);

        await cubit.sendMessage(email: ' Person@example.test ');

        expect(repository.sentEmails, ['Person@example.test']);
        expect(cubit.state.startLoading, isFalse);
        expect(cubit.state.seconds, 30);
        expect(cubit.state.activeContinueButton, isFalse);
        expect(cubit.verificationCodeChallenge.isActive, isTrue);
        expect(AppConstants.verifiedEmailTimes['person@example.test'], 1);
        expect(verificationToastMessages, contains('123456'));
      },
    );

    test(
      'network failure keeps retry available and does not count as sent',
      () async {
        final repository = EmailRepositoryFake()
          ..sendResult = Left(
            const UnknownFailure(message: 'Network unavailable'),
          );
        final cubit = CheckMailCubit(
          sendEmailVerificationUseCase: SendEmailVerificationUseCase(
            repoAbstraction: repository,
          ),
        );
        addTearDown(cubit.close);

        await cubit.sendMessage(email: 'person@example.test');

        expect(cubit.state.startLoading, isFalse);
        expect(cubit.state.seconds, 0);
        expect(cubit.state.errorMessage, 'Network unavailable');
        expect(AppConstants.verifiedEmailTimes, isEmpty);

        repository.sendResult = Right('654321');
        await cubit.sendMessage(email: 'person@example.test');

        expect(repository.sentEmails, hasLength(2));
        expect(cubit.state.seconds, 30);
        expect(cubit.state.errorMessage, isNull);
      },
    );

    test('concurrent calls send only one message', () async {
      final repository = EmailRepositoryFake();
      final pending = Completer<Either<Failure, String>>();
      repository.pendingResult = pending;
      final cubit = CheckMailCubit(
        sendEmailVerificationUseCase: SendEmailVerificationUseCase(
          repoAbstraction: repository,
        ),
      );
      addTearDown(cubit.close);

      final first = cubit.sendMessage(email: 'person@example.test');
      await Future<void>.delayed(Duration.zero);
      await cubit.sendMessage(email: 'person@example.test');
      pending.complete(Right('123456'));
      await first;

      expect(repository.sentEmails, ['person@example.test']);
      expect(cubit.state.seconds, 30);
    });

    test('a resend call during cooldown is ignored', () async {
      final repository = EmailRepositoryFake();
      final cubit = CheckMailCubit(
        sendEmailVerificationUseCase: SendEmailVerificationUseCase(
          repoAbstraction: repository,
        ),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage(email: 'person@example.test');
      await cubit.sendMessage(email: 'person@example.test');

      expect(repository.sentEmails, hasLength(1));
    });

    test('blank email is ignored without making a repository call', () async {
      final repository = EmailRepositoryFake();
      final cubit = CheckMailCubit(
        sendEmailVerificationUseCase: SendEmailVerificationUseCase(
          repoAbstraction: repository,
        ),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage(email: '   ');

      expect(repository.sentEmails, isEmpty);
      expect(cubit.verificationCodeChallenge.isActive, isFalse);
    });

    test('the local send limit blocks a sixth successful send', () async {
      const recipient = 'person@example.test';
      AppConstants.verifiedEmailTimes[recipient] = 5;
      final repository = EmailRepositoryFake();
      final cubit = CheckMailCubit(
        sendEmailVerificationUseCase: SendEmailVerificationUseCase(
          repoAbstraction: repository,
        ),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage(email: recipient);

      expect(repository.sentEmails, isEmpty);
      expect(cubit.state.startLoading, isFalse);
      expect(cubit.state.errorMessage, contains('5 verification codes'));
    });

    test('closing cancels a pending network request', () async {
      final repository = EmailRepositoryFake();
      final pending = Completer<Either<Failure, String>>();
      repository.pendingResult = pending;
      final cubit = CheckMailCubit(
        sendEmailVerificationUseCase: SendEmailVerificationUseCase(
          repoAbstraction: repository,
        ),
      );

      final send = cubit.sendMessage(email: 'person@example.test');
      await Future<void>.delayed(Duration.zero);
      final token = cubit.sendEmailHandler.cancelToken!;
      await cubit.close();
      expect(token.isCancelled, isTrue);

      pending.complete(Right('123456'));
      await send;
      expect(cubit.verificationCodeChallenge.isActive, isFalse);
    });

    test(
      'editing a completed code disables Continue and clears the old code',
      () async {
        final cubit = CheckMailCubit(
          sendEmailVerificationUseCase: SendEmailVerificationUseCase(
            repoAbstraction: EmailRepositoryFake(),
          ),
        );
        addTearDown(cubit.close);
        await cubit.sendMessage(email: 'person@example.test');

        cubit.handleCodeComplete('123456');
        expect(cubit.state.activeContinueButton, isTrue);
        expect(cubit.myCode, '123456');

        cubit.handleCodeChanged();
        expect(cubit.state.activeContinueButton, isFalse);
        expect(cubit.myCode, isNull);

        cubit.handleCodeComplete('12345');
        expect(cubit.state.activeContinueButton, isFalse);
        expect(cubit.myCode, isNull);
      },
    );

    test(
      'a valid email code consumes the challenge and emits success',
      () async {
        final cubit = CheckMailCubit(
          sendEmailVerificationUseCase: SendEmailVerificationUseCase(
            repoAbstraction: EmailRepositoryFake(),
          ),
        );
        addTearDown(cubit.close);
        await cubit.sendMessage(email: 'person@example.test');

        cubit.handleCodeComplete('123456');
        cubit.submitCode('123456');

        expect(cubit.state, isA<email_states.SuccessfulState>());
        expect(cubit.verificationCodeChallenge.isActive, isFalse);
      },
    );

    test(
      'an incorrect email code shows an error and preserves the challenge',
      () async {
        final cubit = CheckMailCubit(
          sendEmailVerificationUseCase: SendEmailVerificationUseCase(
            repoAbstraction: EmailRepositoryFake(),
          ),
        );
        addTearDown(cubit.close);
        await cubit.sendMessage(email: 'person@example.test');

        cubit.handleCodeComplete('123456');
        cubit.submitCode('000000');

        expect(cubit.state, isA<email_states.CheckMailStates>());
        expect(cubit.state, isNot(isA<email_states.SuccessfulState>()));
        expect(cubit.state.errorMessage, 'Invalid or expired code');
        expect(cubit.state.activeContinueButton, isFalse);
        expect(cubit.verificationCodeChallenge.isActive, isTrue);
      },
    );

    testWidgets('the resend countdown ticks and stops when the Cubit closes', (
      tester,
    ) async {
      final cubit = CheckMailCubit(
        sendEmailVerificationUseCase: SendEmailVerificationUseCase(
          repoAbstraction: EmailRepositoryFake(),
        ),
      );
      await cubit.sendMessage(email: 'person@example.test');
      expect(cubit.state.seconds, 30);

      await tester.pump(const Duration(seconds: 1));
      expect(cubit.state.seconds, 29);

      await cubit.close();
      await tester.pump(const Duration(seconds: 5));
      expect(cubit.state.seconds, 29);
    });
  });

  group('phone verification handler', () {
    test(
      'success stores the challenge and starts the resend cooldown',
      () async {
        final repository = PhoneRepositoryFake();
        final cubit = CheckPhoneCubit(
          sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
            repoAbstraction: repository,
          ),
        );
        addTearDown(cubit.close);

        await cubit.sendMessage(phone: '+201069784231');

        expect(repository.sentPhones, ['+201069784231']);
        expect(cubit.state.startLoading, isFalse);
        expect(cubit.state.seconds, 30);
        expect(cubit.state.activeContinueButton, isFalse);
        expect(cubit.verificationCodeChallenge.isActive, isTrue);
        expect(AppConstants.verifiedPhoneTimes['+201069784231'], 1);
        expect(verificationToastMessages, contains('123456'));
      },
    );

    test(
      'network failure releases loading and leaves retry available',
      () async {
        final repository = PhoneRepositoryFake()
          ..sendResult = Left(
            const UnknownFailure(message: 'Network unavailable'),
          );
        final cubit = CheckPhoneCubit(
          sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
            repoAbstraction: repository,
          ),
        );
        addTearDown(cubit.close);

        await cubit.sendMessage(phone: '+201069784231');

        expect(cubit.state.startLoading, isFalse);
        expect(cubit.state.seconds, 0);
        expect(cubit.state.errorMessage, 'Network unavailable');
        expect(AppConstants.verifiedPhoneTimes, isEmpty);
      },
    );

    test('a failed phone send can be retried successfully', () async {
      const String recipient = '+201069784231';
      final PhoneRepositoryFake repository = PhoneRepositoryFake()
        ..sendResult = const Left(
          UnknownFailure(message: 'Network unavailable'),
        );
      final CheckPhoneCubit cubit = CheckPhoneCubit(
        sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
          repoAbstraction: repository,
        ),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage(phone: recipient);
      repository.sendResult = const Right('654321');
      await cubit.sendMessage(phone: recipient);

      expect(repository.sentPhones, [recipient, recipient]);
      expect(cubit.state.seconds, 30);
      expect(cubit.state.errorMessage, isNull);
      expect(verificationToastMessages, contains('654321'));
    });

    test('a blank phone is ignored without a repository call', () async {
      final PhoneRepositoryFake repository = PhoneRepositoryFake();
      final CheckPhoneCubit cubit = CheckPhoneCubit(
        sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
          repoAbstraction: repository,
        ),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage(phone: '   ');

      expect(repository.sentPhones, isEmpty);
      expect(cubit.verificationCodeChallenge.isActive, isFalse);
    });

    test('the local send limit blocks a sixth successful send', () async {
      const recipient = '+201069784231';
      AppConstants.verifiedPhoneTimes[recipient] = 5;
      final repository = PhoneRepositoryFake();
      final cubit = CheckPhoneCubit(
        sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
          repoAbstraction: repository,
        ),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage(phone: recipient);

      expect(repository.sentPhones, isEmpty);
      expect(cubit.state.startLoading, isFalse);
      expect(cubit.state.errorMessage, contains('5 verification codes'));
    });

    test('concurrent calls send only one phone code', () async {
      final repository = PhoneRepositoryFake();
      final pending = Completer<Either<Failure, String>>();
      repository.pendingResult = pending;
      final cubit = CheckPhoneCubit(
        sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
          repoAbstraction: repository,
        ),
      );
      addTearDown(cubit.close);

      final first = cubit.sendMessage(phone: '+201069784231');
      await Future<void>.delayed(Duration.zero);
      await cubit.sendMessage(phone: '+201069784231');
      pending.complete(Right('123456'));
      await first;

      expect(repository.sentPhones, ['+201069784231']);
      expect(cubit.state.seconds, 30);
    });

    test('a phone resend call during cooldown is ignored', () async {
      final repository = PhoneRepositoryFake();
      final cubit = CheckPhoneCubit(
        sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
          repoAbstraction: repository,
        ),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage(phone: '+201069784231');
      await cubit.sendMessage(phone: '+201069784231');

      expect(repository.sentPhones, hasLength(1));
    });

    test(
      'closing cancels a pending phone request and discards its code',
      () async {
        final repository = PhoneRepositoryFake();
        final pending = Completer<Either<Failure, String>>();
        repository.pendingResult = pending;
        final cubit = CheckPhoneCubit(
          sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
            repoAbstraction: repository,
          ),
        );

        final send = cubit.sendMessage(phone: '+201069784231');
        await Future<void>.delayed(Duration.zero);
        final token = cubit.sendPhoneHandler.cancelToken!;
        await cubit.close();
        expect(token.isCancelled, isTrue);

        pending.complete(Right('123456'));
        await send;
        expect(cubit.verificationCodeChallenge.isActive, isFalse);
        expect(AppConstants.verifiedPhoneTimes, isEmpty);
      },
    );

    test(
      'invalid code disables Continue and exposes an inline error',
      () async {
        final cubit = CheckPhoneCubit(
          sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
            repoAbstraction: PhoneRepositoryFake(),
          ),
        );
        addTearDown(cubit.close);
        await cubit.sendMessage(phone: '+201069784231');
        cubit.enableOrDisableContinueButton(true);

        cubit.submitCode('000000');

        expect(cubit.state.startLoading, isFalse);
        expect(cubit.state.activeContinueButton, isFalse);
        expect(cubit.state.errorMessage, 'Invalid or expired code');
        expect(cubit.clearText, isTrue);
      },
    );

    test(
      'editing a completed code disables Continue and clears the old code',
      () async {
        final cubit = CheckPhoneCubit(
          sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
            repoAbstraction: PhoneRepositoryFake(),
          ),
        );
        addTearDown(cubit.close);
        await cubit.sendMessage(phone: '+201069784231');

        cubit.handleCodeComplete('123456');
        expect(cubit.state.activeContinueButton, isTrue);
        expect(cubit.myCode, '123456');

        cubit.handleCodeChanged();
        expect(cubit.state.activeContinueButton, isFalse);
        expect(cubit.myCode, isNull);

        cubit.handleCodeComplete('12345');
        expect(cubit.state.activeContinueButton, isFalse);
        expect(cubit.myCode, isNull);
      },
    );

    test(
      'a valid phone code consumes the challenge and emits success',
      () async {
        final cubit = CheckPhoneCubit(
          sendWhatsappVerificationUseCase: SendPhoneVerificationUseCase(
            repoAbstraction: PhoneRepositoryFake(),
          ),
        );
        addTearDown(cubit.close);
        await cubit.sendMessage(phone: '+201069784231');

        cubit.handleCodeComplete('123456');
        cubit.submitCode('123456');

        expect(cubit.state, isA<phone_states.SuccessfulState>());
        expect(cubit.verificationCodeChallenge.isActive, isFalse);
      },
    );
  });
}

class EmailRepositoryFake
    extends EmailCheckAndSendVerificationRepositoryAbstraction {
  final List<String> sentEmails = [];
  Either<Failure, String> sendResult = Right('123456');
  Completer<Either<Failure, String>>? pendingResult;

  @override
  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) async => const Right(false);

  @override
  Future<Either<Failure, String>> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) {
    sentEmails.add(email);
    return pendingResult?.future ?? Future.value(sendResult);
  }

  @override
  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async => const Right(unit);
}

class PhoneRepositoryFake
    extends PhoneCheckAndSendVerificationRepositoryAbstraction {
  final List<String> sentPhones = [];
  Either<Failure, String> sendResult = Right('123456');
  Completer<Either<Failure, String>>? pendingResult;

  @override
  Future<Either<Failure, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => const Right(false);

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) {
    sentPhones.add(fullPhoneNumberWithPlusAndCountryKey);
    return pendingResult?.future ?? Future.value(sendResult);
  }
}
