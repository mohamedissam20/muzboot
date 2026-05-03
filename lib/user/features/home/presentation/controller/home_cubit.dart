import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_banners_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_partitions_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_top_rated_use_case.dart';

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

    final List<dynamic> results = await Future.wait<dynamic>([
      _loadBanners(),
      _loadPartitions(),
      _loadTopRated(),
    ]);

    final Either<Failure, List> bannersResult =
        results[0] as Either<Failure, List>;
    final Either<Failure, List<PartitionEntity>> partitionsResult =
        results[1] as Either<Failure, List<PartitionEntity>>;
    final Either<Failure, List> topRatedResult =
        results[2] as Either<Failure, List>;

    Failure? firstError;
    List banners = [];
    List<PartitionEntity> partitions = <PartitionEntity>[];
    List topRated = [];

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
      HomeLoaded(banners: banners, partitions: partitions, topRated: topRated),
    );
  }

  Future<Either<Failure, List>> _loadBanners() async {
    getBannersCancelToken?.cancel();
    getBannersCancelToken = CancelToken();

    final result = await getBannersUseCase.call(
      cancelToken: getBannersCancelToken!,
    );

    cancelGetBrandsToken();
    return result;
  }

  Future<Either<Failure, List<PartitionEntity>>> _loadPartitions() async {
    getPartitionsCancelToken?.cancel();
    getPartitionsCancelToken = CancelToken();

    final result = await getPartitionsUseCase.call(
      cancelToken: getPartitionsCancelToken!,
    );

    cancelGetPartitionsToken();
    return result;
  }

  Future<Either<Failure, List>> _loadTopRated() async {
    getTopRatedCancelToken?.cancel();
    getTopRatedCancelToken = CancelToken();

    final result = await getTopRatedUseCase.call(
      cancelToken: getTopRatedCancelToken!,
    );

    cancelGetTopRatedToken();
    return result;
  }
}
