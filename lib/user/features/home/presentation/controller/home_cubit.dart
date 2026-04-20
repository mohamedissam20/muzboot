import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_banners_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_partitions_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_top_rated_use_case.dart';

import '../../domain/entities/banners_with_real_offer_values.dart';
import 'home_states.dart';

class HomeCubit extends Cubit<HomeStates> {
  final GetBannersUseCase getBannersUseCase;
  final GetPartitionsUseCase getPartitionsUseCase;
  final GetTopRatedUseCase getTopRatedUseCase;

  HomeCubit({
    required this.getBannersUseCase,
    required this.getPartitionsUseCase,
    required this.getTopRatedUseCase,
  }) : super(const HomeLoading());

  CancelToken? getBannersCancelToken;
  void cancelGetBrandsToken() => getBannersCancelToken?.cancel();

  CancelToken? getPartitionsCancelToken;
  void cancelGetPartitionsToken() => getPartitionsCancelToken?.cancel();

  CancelToken? getTopRatedCancelToken;
  void cancelGetTopRatedToken() => getTopRatedCancelToken?.cancel();

  @override
  void emit(HomeStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelGetBrandsToken();
    cancelGetPartitionsToken();
    cancelGetTopRatedToken();
    return super.close();
  }

  Future<void> getHomeScreenData() async {
    emit(const HomeLoading());

    final List<dynamic> results = await Future.wait<dynamic>(
      [
        _loadBanners(),
        _loadPartitions(),
        _loadTopRated(),
      ],
    );

    final Either<AppError, List<BannersWithRealOfferValues>> bannersResult =
        results[0] as Either<AppError, List<BannersWithRealOfferValues>>;
    final Either<AppError, List<PartitionEntity>> partitionsResult =
        results[1] as Either<AppError, List<PartitionEntity>>;
    final Either<AppError, List<RealValuesAbstractClass>> topRatedResult =
        results[2] as Either<AppError, List<RealValuesAbstractClass>>;

    AppError? firstError;
    List<BannersWithRealOfferValues> banners = <BannersWithRealOfferValues>[];
    List<PartitionEntity> partitions = <PartitionEntity>[];
    List<RealValuesAbstractClass> topRated = <RealValuesAbstractClass>[];

    bannersResult.fold(
      (error) => firstError ??= error,
      (data) => banners = data,
    );
    partitionsResult.fold(
      (error) => firstError ??= error,
      (data) => partitions = data,
    );
    topRatedResult.fold(
      (error) => firstError ??= error,
      (data) => topRated = data,
    );

    if (firstError != null) {
      emit(HomeError(firstError!.message));
      return;
    }

    emit(
      HomeLoaded(
        banners: banners,
        partitions: partitions,
        topRated: topRated,
      ),
    );
  }

  Future<Either<AppError, List<BannersWithRealOfferValues>>>
      _loadBanners() async {
    getBannersCancelToken?.cancel();
    getBannersCancelToken = CancelToken();

    final result = await getBannersUseCase.call(
      cancelToken: getBannersCancelToken!,
    );

    cancelGetBrandsToken();
    return result;
  }

  Future<Either<AppError, List<PartitionEntity>>> _loadPartitions() async {
    getPartitionsCancelToken?.cancel();
    getPartitionsCancelToken = CancelToken();

    final result = await getPartitionsUseCase.call(
      cancelToken: getPartitionsCancelToken!,
    );

    cancelGetPartitionsToken();
    return result;
  }

  Future<Either<AppError, List<RealValuesAbstractClass>>> _loadTopRated()
      async {
    getTopRatedCancelToken?.cancel();
    getTopRatedCancelToken = CancelToken();

    final result = await getTopRatedUseCase.call(
      cancelToken: getTopRatedCancelToken!,
    );

    cancelGetTopRatedToken();
    return result;
  }
}
