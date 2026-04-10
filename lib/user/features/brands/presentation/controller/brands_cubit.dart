import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_states.dart';

import '../../../../../shared/app_constants.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_entity.dart';
import '../../../../../shared/shared_entities_and_models/brand/brand_entity.dart';
import '../../domain/use_cases/get_brands_use_case.dart';

class BrandsCubit extends Cubit<BrandsStates> {
  final GetBrandsUseCase getBrandsUseCase;
  BrandsCubit({required this.getBrandsUseCase}) : super(BrandsStates.initial());

  CancelToken? getBrandsCancelToken;

  @override
  void emit(BrandsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    getBrandsCancelToken?.cancel();
    return super.close();
  }

  List<BrandEntity> brands = [];

  Future<void> getBrands({required PartitionEntity partitionEntity}) async {
    emit(state.copyWith(loadingState: Loading()));

    getBrandsCancelToken?.cancel();
    getBrandsCancelToken = CancelToken();

    final Either<Failure, List<BrandEntity>> getBrandsResult =
        await getBrandsUseCase.call(
          accessToken: AppConstants.accessToken,
          partitionId: partitionEntity.partitionName,
          cancelToken: getBrandsCancelToken!,
        );

    return await getBrandsResult.fold(
      (Failure failure) {
        return emit(
          state.copyWith(loadingState: FailureLoading(failure.message)),
        );
      },
      (List<BrandEntity> brandsResult) async {
        brands = brandsResult;
        return emit(state.copyWith(loadingState: SuccessfulLoading()));
      },
    );
  }
}
