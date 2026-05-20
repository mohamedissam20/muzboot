import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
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
  }) : super(HomeStates.initial()){
    scrollController.addListener(_scrollListener);
  }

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

  List banners = [];
  List<PartitionEntity> partitions = [];
  List topRated = [];

  ScrollController scrollController = ScrollController();

  @override
  Future<void> close() {
    cancelGetBrandsToken();
    cancelGetPartitionsToken();
    cancelGetTopRatedToken();
    scrollController.dispose();
    return super.close();
  }

  // void _scrollListener() {
  //   if (scrollController.offset >= scrollController.position.maxScrollExtent &&
  //       !scrollController.position.outOfRange) {
  //     emit(state.copyWith(isAtBottom: true));
  //   } else {
  //     emit(state.copyWith(isAtBottom: false));
  //   }
  // }

  double lastOffset = 0;
  void _scrollListener() {
    if(scrollController.hasClients){
      lastOffset = scrollController.offset;
    }
  }

  Future<void> getHomeScreenData() async {
    emit(state.copyWith(loadingState: Loading()));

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
    banners = [];
    partitions = <PartitionEntity>[];
    topRated = [];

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
      emit(state.copyWith(loadingState: FailureLoading(firstError!.message)));
      return;
    }

    emit(state.copyWith(loadingState: SuccessfulLoading()));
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

  void searchState() {
    if (!state.isSearchState) {
      emit(state.copyWith(isSearchState: true));
    }
  }

  void cancelSearchState() {
    FocusManager.instance.primaryFocus!.unfocus();
    emit(state.copyWith(isSearchState: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.jumpTo(lastOffset);
      }
    });
  }
}
