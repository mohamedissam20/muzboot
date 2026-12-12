import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

void main() {
  test('load more states compare the data that drives their UI', () {
    expect(
      const ShowButton(nextPageToken: 'page-1'),
      isNot(const ShowButton(nextPageToken: 'page-2')),
    );
    expect(
      const ErrorButton('Load failed'),
      isNot(const ErrorButton('Try again')),
    );
    expect(
      const ErrorButton('Load failed', 'page-1'),
      isNot(const ErrorButton('Load failed', 'page-2')),
    );
  });

  test('simple loading states remain value-equal', () {
    expect(const HideButton(), const HideButton());
    expect(const LoadingButton(), const LoadingButton());
    expect(const Loading(), const Loading());
    expect(const SuccessfulLoading(), const SuccessfulLoading());
    expect(const FailureLoading('Failed'), isNot(const FailureLoading('Done')));
  });
}
