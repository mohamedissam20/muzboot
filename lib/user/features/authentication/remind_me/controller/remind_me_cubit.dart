import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';

import '../../../../core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import '../../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'handlers/remind_me_handler.dart';
import 'remind_me_states.dart';

class RemindMeCubit extends Cubit<RemindMeStates> {
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;

  late final RemindMeHandler remindMeHandler;

  RemindMeCubit({
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    CacheHelper? cacheHelper,
    SecureStorageHelper? secureStorageHelper,
  }) : super(RemindMeStates.initial()) {
    remindMeHandler = RemindMeHandler(
      this,
      refreshTokenUseCase: refreshTokenUseCase,
      getUserUseCase: getUserUseCase,
      getLikesUseCase: getLikesUseCase,
      cacheHelper: cacheHelper,
      secureStorageHelper: secureStorageHelper,
    );
  }

  @override
  Future<void> close() async {
    remindMeHandler.dispose();
    await super.close();
  }

  @override
  void emit(RemindMeStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  String? name;
  String? image;
  GlobalKey<FormState> key = GlobalKey<FormState>();

  UserDataEntity? navigationUserDataEntity;

  Future<void> getUserData({required UserDataEntity? userData}) =>
      remindMeHandler.getUserData(userData: userData);

  Future<RemoveSavedAccountResult> removeSavedAccount() =>
      remindMeHandler.removeSavedAccount();

  Future<Either<Failure, Unit>> activateSavedAccount() =>
      remindMeHandler.activateSavedAccount();

  Future<Either<Failure, Unit>> prepareForAnotherAccount() =>
      remindMeHandler.prepareForAnotherAccount();
}
