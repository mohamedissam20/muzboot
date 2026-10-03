import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/brands/domain/use_cases/get_brands_use_case.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';

import '../brands_cubit.dart';

class BrandsHandler {
  final BrandsCubit _cubit;
  final GetBrandsUseCase getBrandsUseCase;

  BrandsHandler(
    this._cubit, {
    required this.getBrandsUseCase,
  });

  CancelToken? getBrandsCancelToken;

  Future<void> getBrands({required PartitionEntity partitionEntity}) async {
    if (_cubit.isClosed) return;

    _cubit.emit(_cubit.state.copyWith(loadingState: Loading()));

    getBrandsCancelToken?.cancel();
    getBrandsCancelToken = CancelToken();

    final Either<Failure, List<BrandEntity>> result = await getBrandsUseCase.call(
      partitionId: partitionEntity.partitionId,
      cancelToken: getBrandsCancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (Failure failure) {
        _cubit.emit(
          _cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
        );
      },
      (List<BrandEntity> brandsResult) {
        _cubit.brands = brandsResult;
        _cubit.emit(_cubit.state.copyWith(loadingState: SuccessfulLoading()));
      },
    );
  }

  void dispose() {
    getBrandsCancelToken?.cancel();
  }
}
