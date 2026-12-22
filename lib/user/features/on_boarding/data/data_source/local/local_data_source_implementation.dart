import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/features/on_boarding/data/data_source/local/local_data_source_abstraction.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  final CacheHelper cacheHelper;

  LocalDataSourceImplementation({required this.cacheHelper});

  @override
  Future<Either<Failure, Unit>> completeOnBoarding() {
    return cacheHelper.saveData(
      key: cacheHelper.onBoardingSkipKey,
      value: true,
    );
  }
}
