import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_banners_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_partitions_use_case.dart';
import 'package:shopping/user/features/home/domain/use_cases/get_top_rated_use_case.dart';

import 'handlers/home_handler.dart';
import 'home_states.dart';

class HomeCubit extends Cubit<HomeStates> {
  final GetBannersUseCase getBannersUseCase;
  final GetPartitionsUseCase getPartitionsUseCase;
  final GetTopRatedUseCase getTopRatedUseCase;

  late final HomeHandler homeHandler;

  HomeCubit({
    required this.getBannersUseCase,
    required this.getPartitionsUseCase,
    required this.getTopRatedUseCase,
  }) : super(HomeStates.initial()) {
    homeHandler = HomeHandler(
      this,
      getBannersUseCase: getBannersUseCase,
      getPartitionsUseCase: getPartitionsUseCase,
      getTopRatedUseCase: getTopRatedUseCase,
    );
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
  Future<void> close() async {
    homeHandler.dispose();
    scrollController.dispose();
    await super.close();
  }

  double lastOffset = 0;
  void _scrollListener() {
    if (scrollController.hasClients) {
      lastOffset = scrollController.offset;
    }
  }

  Future<void> getHomeScreenData() => homeHandler.getHomeScreenData();

  void searchState() => homeHandler.searchState();

  void cancelSearchState() => homeHandler.cancelSearchState();
}
