import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_banners_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_partitions_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_top_rated_use_case.dart';

import '../../../../../shared/app_constants.dart';
import '../../../../../shared/shared_entities_and_models/banner/banners_with_real_offer_values.dart';
import 'home_states.dart';

class HomeCubit extends Cubit<HomeStates> {
  final GetBannersUseCase getBannersUseCase;
  final GetPartitionsUseCase getPartitionsUseCase;
  final GetTopRatedUseCase getTopRatedUseCase;

  HomeCubit({
    required this.getBannersUseCase,
    required this.getPartitionsUseCase,
    required this.getTopRatedUseCase,
  }) : super(HomeStates.initial());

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

  List<BannersWithRealOfferValues> banners = [];
  List<PartitionEntity> partitions = [];
  List<RealValuesAbstractClass> topRated = [];

  Future<void> getHomeScreenData() async {
    emit(state.copyWith(loadingState: Loading()));

    Failure? anyFailure;

    await Future.wait([
      _loadBanners((f) => anyFailure ??= f),
      _loadPartitions((f) => anyFailure ??= f),
      _loadTopRated((f) => anyFailure ??= f),
    ]);

    if (anyFailure != null) {
      return emit(
        state.copyWith(loadingState: FailureLoading(anyFailure!.message)),
      );
    }

    emit(state.copyWith(loadingState: SuccessfulLoading()));
  }

  Future<void> _loadBanners(void Function(Failure) setFailure) async {
    banners = [];

    getBannersCancelToken?.cancel();
    getBannersCancelToken = CancelToken();

    final result = await getBannersUseCase.call(
      accessToken: AppConstants.accessToken,
      cancelToken: getBannersCancelToken!,
    );

    cancelGetBrandsToken();

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => throw Exception());
      setFailure(failure);
      return;
    } else {
      banners = result.getOrElse(() => throw Exception());
    }
  }

  Future<void> _loadPartitions(void Function(Failure) setFailure) async {
    partitions = [];
    getPartitionsCancelToken?.cancel();
    getPartitionsCancelToken = CancelToken();

    final result = await getPartitionsUseCase.call(
      accessToken: AppConstants.accessToken,
      cancelToken: getPartitionsCancelToken!,
    );

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => throw Exception());
      return setFailure(failure);
    } else {
      final List<PartitionEntity> partitionsResult = result.getOrElse(
        () => throw Exception(),
      );
      partitions = partitionsResult;
    }
  }

  Future<void> _loadTopRated(void Function(Failure) setFailure) async {
    topRated = [];

    getTopRatedCancelToken?.cancel();
    getTopRatedCancelToken = CancelToken();

    final result = await getTopRatedUseCase.call(
      accessToken: AppConstants.accessToken,
      cancelToken: getTopRatedCancelToken!,
    );

    cancelGetTopRatedToken();

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => throw Exception());
      return setFailure(failure);
    } else {
      topRated = result.getOrElse(() => throw Exception());
    }
  }
}
