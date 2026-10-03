import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import 'package:shopping/user/features/authentication/splash/controller/splash_states.dart';

import '../../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'handlers/splash_handler.dart';

class SplashCubit extends Cubit<SplashStates> {
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;

  late final SplashHandler splashHandler;

  SplashCubit({
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
  }) : super(SplashStates.initial()) {
    splashHandler = SplashHandler(
      this,
      refreshTokenUseCase: refreshTokenUseCase,
      getUserUseCase: getUserUseCase,
      getLikesUseCase: getLikesUseCase,
    );
  }

  bool performTheAnimation = true;

  @override
  void emit(SplashStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    splashHandler.dispose();
    await super.close();
  }

  Future<void> startTheVideo() => splashHandler.startTheVideo();

  Future<void> gettingData() => splashHandler.gettingData();
}
