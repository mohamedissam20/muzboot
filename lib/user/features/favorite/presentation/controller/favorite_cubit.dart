import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/favorite/domain/use_cases/delete_fake_like_use_case.dart';
import 'package:shopping/user/features/favorite/presentation/controller/favorite_states.dart';

import 'handlers/favorite_handler.dart';

class FavoriteCubit extends Cubit<FavoriteStates> {
  final SharedRepositoryImplementationMethods sharedMethods;
  final DeleteFakeLikeUseCase deleteFakeLikeUseCase;

  late final FavoriteHandler favoriteHandler;

  FavoriteCubit({
    required this.sharedMethods,
    required this.deleteFakeLikeUseCase,
  }) : super(FavoriteStates.initial()) {
    favoriteHandler = FavoriteHandler(
      this,
      sharedMethods: sharedMethods,
      deleteFakeLikeUseCase: deleteFakeLikeUseCase,
    );
  }

  CancelToken? getProductCancelToken;
  CancelToken? deleteFakeLikeCancelToken;

  @override
  void emit(FavoriteStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    favoriteHandler.dispose();
    await super.close();
  }

  int fake = 0;

  Future<void> getLikedItems() => favoriteHandler.getLikedItems();

  Future<void> loadMoreItems() => favoriteHandler.loadMoreItems();
}
