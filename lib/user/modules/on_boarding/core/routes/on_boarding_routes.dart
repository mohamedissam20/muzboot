import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';
import 'package:shopping/user/modules/on_boarding/core/main/on_boarding_main.dart';
import 'package:shopping/user/modules/on_boarding/core/routes/on_boarding_route_paths.dart';
import 'package:shopping/user/modules/on_boarding/presentation/controller/on_boarding_cubit.dart';
import 'package:shopping/user/modules/on_boarding/presentation/screen/on_boarding_screen.dart';

class OnBoardingRoutes {
  static GoRoute route({
    required GetIt serviceLocator,
    required void Function(BuildContext navigationContext) onNavigateToRegister,
  }) {
    return GoRoute(
      path: OnBoardingRoutePaths.onBoardingScreen,
      name: OnBoardingRoutePaths.onBoardingScreen,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider(
              create: (BuildContext onBoardingContext) =>
                  serviceLocator<OnBoardingCubit>(),
              child: OnBoardingMain(
                child: OnBoardingScreen(
                  onNavigateToRegister: onNavigateToRegister,
                ),
              ),
            ),
          ),
    );
  }
}
