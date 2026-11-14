import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/error_mapper.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';

void main() {
  test('preserves a typed Failure passed to the mapper', () {
    const UnknownFailure originalFailure = UnknownFailure(
      message: 'typed boundary failure',
    );

    final Failure mappedFailure = FailureMapper.fromObject(
      originalFailure,
      StackTrace.current,
    );

    expect(mappedFailure, same(originalFailure));
  });

  test('continues mapping non-exception thrown objects', () {
    final Object thrownValue = <String, String>{'reason': 'invalid'};

    final Failure mappedFailure = FailureMapper.fromObject(
      thrownValue,
      StackTrace.current,
    );

    expect(mappedFailure, isA<ThrownObjectFailure>());
    expect(mappedFailure.rawError, same(thrownValue));
  });
}
