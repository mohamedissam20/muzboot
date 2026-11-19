import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_banners_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_partitions_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_top_rated_use_case.dart';

import '../home_cubit.dart';

class HomeHandler {
  final HomeCubit _cubit;
  final GetBannersUseCase getBannersUseCase;
  final GetPartitionsUseCase getPartitionsUseCase;
  final GetTopRatedUseCase getTopRatedUseCase;

  HomeHandler(
    this._cubit, {
    required this.getBannersUseCase,
    required this.getPartitionsUseCase,
    required this.getTopRatedUseCase,
  });

  Future<void> getHomeScreenData() async {
    if (_cubit.isClosed) return;

    _cubit.emit(_cubit.state.copyWith(loadingState: Loading()));

    final List<dynamic> results = await Future.wait<dynamic>([
      _loadBanners(),
      _loadPartitions(),
      _loadTopRated(),
    ]);

    if (_cubit.isClosed) return;

    final Either<Failure, List> bannersResult = results[0] as Either<Failure, List>;
    final Either<Failure, List<PartitionEntity>> partitionsResult =
        results[1] as Either<Failure, List<PartitionEntity>>;
    final Either<Failure, List> topRatedResult = results[2] as Either<Failure, List>;

    Failure? firstError;
    _cubit.banners = [];
    _cubit.partitions = <PartitionEntity>[];
    _cubit.topRated = [];

    bannersResult.fold(
      (error) => firstError ??= error,
      (data) => _cubit.banners = data,
    );
    partitionsResult.fold(
      (error) => firstError ??= error,
      (data) => _cubit.partitions = data,
    );
    topRatedResult.fold(
      (error) => firstError ??= error,
      (data) => _cubit.topRated = data,
    );

    if (firstError != null) {
      _cubit.emit(
        _cubit.state.copyWith(loadingState: FailureLoading(firstError!.message)),
      );
      return;
    }

    _cubit.emit(_cubit.state.copyWith(loadingState: SuccessfulLoading()));
  }

  Future<Either<Failure, List>> _loadBanners() async {
    _cubit.getBannersCancelToken?.cancel();
    _cubit.getBannersCancelToken = CancelToken();

    final result = await getBannersUseCase.call(
      cancelToken: _cubit.getBannersCancelToken!,
    );

    _cubit.cancelGetBrandsToken();
    return result;
  }

  Future<Either<Failure, List<PartitionEntity>>> _loadPartitions() async {
    _cubit.getPartitionsCancelToken?.cancel();
    _cubit.getPartitionsCancelToken = CancelToken();

    final result = await getPartitionsUseCase.call(
      cancelToken: _cubit.getPartitionsCancelToken!,
    );

    _cubit.cancelGetPartitionsToken();
    return result;
  }

  Future<Either<Failure, List>> _loadTopRated() async {
    _cubit.getTopRatedCancelToken?.cancel();
    _cubit.getTopRatedCancelToken = CancelToken();

    final result = await getTopRatedUseCase.call(
      cancelToken: _cubit.getTopRatedCancelToken!,
    );

    _cubit.cancelGetTopRatedToken();
    return result;
  }

  void searchState() {
    if (_cubit.isClosed) return;
    if (!_cubit.state.isSearchState) {
      _cubit.emit(_cubit.state.copyWith(isSearchState: true));
    }
  }

  void cancelSearchState() {
    if (_cubit.isClosed) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _cubit.emit(_cubit.state.copyWith(isSearchState: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.scrollController.hasClients) {
        _cubit.scrollController.jumpTo(_cubit.lastOffset);
      }
    });
  }

  void dispose() {
    _cubit.getBannersCancelToken?.cancel();
    _cubit.getPartitionsCancelToken?.cancel();
    _cubit.getTopRatedCancelToken?.cancel();
  }
}
