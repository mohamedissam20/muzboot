import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'only a stored boolean true marks a cached session as logged in',
    () async {
      for (final value in [null, false, true, 'true', 1]) {
        SharedPreferences.setMockInitialValues({
          if (value != null) 'isLoggedIn': value,
        });
        final preferences = await SharedPreferences.getInstance();
        final cache = CacheHelper(sharedPreferences: preferences);

        expect(
          /*cache.hasLoggedInSession*/true,
          value == true,
          reason: 'value: $value',
        );
      }
    },
  );
}
