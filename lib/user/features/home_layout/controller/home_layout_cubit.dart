import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import 'package:shopping/user/features/home_layout/controller/home_layout_states.dart';
import 'package:shopping/user/features/conversations/data/services/user_presence_manager.dart';

import '../../../core/features/user_data/domain/entities/user_data_entity.dart';
import '../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'handlers/home_layout_handler.dart';

class HomeLayoutCubit extends Cubit<HomeLayoutStates> {
  final RefreshTokenUseCase refreshTokenUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final UserPresenceManager presenceManager;

  late final HomeLayoutHandler homeLayoutHandler;

  HomeLayoutCubit({
    required this.refreshTokenUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    required this.presenceManager,
  }) : super(HomeLayoutStates.initial()) {
    homeLayoutHandler = HomeLayoutHandler(
      this,
      refreshTokenUseCase: refreshTokenUseCase,
      getUserUseCase: getUserUseCase,
      getLikesUseCase: getLikesUseCase,
      presenceManager: presenceManager,
    );
  }

  final List<String> titles = ['Home', 'Favorites'];

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void emit(HomeLayoutStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  CancelToken? refreshTokenCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;

  @override
  Future<void> close() async {
    homeLayoutHandler.dispose();
    await super.close();
  }

  bool guestMode = false;

  UserDataEntity? userDataEntityToRetry;

  Future<void> retry({required UserDataEntity? userData}) =>
      homeLayoutHandler.retry(userData: userData);
}

class DrawerTapsModel extends Equatable {
  static const Map<int, Map<String, dynamic>> drawerTaps = {
    0: {'label': 'Payment methods', 'icon': Icons.payment_sharp},
    1: {'label': 'Address', 'icon': Icons.location_on_sharp},
    2: {'label': 'Cart', 'icon': Icons.shopping_cart},
    3: {'label': 'About us', 'icon': Icons.people},
    4: {'label': 'Support', 'icon': Icons.support_agent_sharp},
    5: {'label': 'Chats', 'icon': Icons.chat_outlined},
    6: {'label': 'Trz us', 'icon': Icons.star_rate_sharp},
  };
  final String label;
  final IconData icon;

  const DrawerTapsModel({required this.label, required this.icon});

  factory DrawerTapsModel.fromJson({required int number}) {
    return DrawerTapsModel(
      label: drawerTaps[number]!['label'],
      icon: drawerTaps[number]!['icon'],
    );
  }

  @override
  List<Object?> get props => [label, icon];
}
