import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/utils/verification_code_challenge.dart';

void main() {
  test('accepts a valid code once and consumes the challenge', () {
    final now = DateTime(2026, 11, 1, 12);
    final challenge = VerificationCodeChallenge(now: () => now);
    challenge.issue('123456');

    expect(challenge.isActive, isTrue);
    expect(challenge.verify('123456'), isTrue);
    expect(challenge.isActive, isFalse);
    expect(challenge.verify('123456'), isFalse);
  });

  test('expires a code after five minutes', () {
    var now = DateTime(2026, 11, 1, 12);
    final challenge = VerificationCodeChallenge(now: () => now);
    challenge.issue('123456');
    now = now.add(const Duration(minutes: 5));

    expect(challenge.verify('123456'), isFalse);
    expect(challenge.isActive, isFalse);
  });

  test('invalidates a code after five incorrect attempts', () {
    final challenge = VerificationCodeChallenge(
      now: () => DateTime(2026, 11, 1, 12),
    )..issue('123456');

    for (var attempt = 0; attempt < 5; attempt++) {
      expect(challenge.verify('000000'), isFalse);
    }

    expect(challenge.isActive, isFalse);
    expect(challenge.verify('123456'), isFalse);
  });

  test('a newly issued code invalidates the previous code', () {
    final challenge = VerificationCodeChallenge(
      now: () => DateTime(2026, 11, 1, 12),
    )..issue('111111');

    challenge.issue('222222');

    expect(challenge.verify('111111'), isFalse);
    expect(challenge.verify('222222'), isTrue);
  });
}
