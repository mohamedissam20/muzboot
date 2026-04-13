import 'package:shopping/user/core/app_cubit/app_cubit.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/features/get_user_data/domain/emtities/user_entity.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:shopping/user/core/services/local/cache_helper.dart';

class Constants {
  static CacheHelper cacheHelper = user_di.sl<CacheHelper>();
  static SecureStorageHelper secureStorageHelper = user_di
      .sl<SecureStorageHelper>();
  static AppCubit appCubit = user_di.sl<AppCubit>();

  static UserEntity? user;
}
