import 'package:shopping/user/core/app_cubit/presentation/controller/app_cubit.dart';
import 'package:shopping/shared/secure_storage_helper/secure_storage_helper.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:shopping/shared/cache_helper/cache_helper.dart';

import '../features/home/presentation/controller/home_cubit.dart';

class Constants{
  static CacheHelper cacheHelper = user_di.sl<CacheHelper>();
  static SecureStorageHelper secureStorageHelper = user_di.sl<SecureStorageHelper>();
  static AppCubit appCubit = user_di.sl<AppCubit>();

  static UserEntity? user;
}