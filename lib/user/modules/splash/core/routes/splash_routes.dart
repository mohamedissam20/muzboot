import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';
import 'package:shopping/user/modules/splash/core/main/splash_main.dart';
import 'package:shopping/user/modules/splash/core/routes/splash_route_paths.dart';
import 'package:shopping/user/modules/splash/domain/entities/splash_startup_resolution_entity.dart';
import 'package:shopping/user/modules/splash/presentation/controller/splash_cubit.dart';
import 'package:shopping/user/modules/splash/presentation/screen/splash_screen.dart';

class SplashRoutes {

  static GoRoute route({required GetIt serviceLocator, required void Function(BuildContext navigationContext, SplashStartupResolutionEntity resolution) onNavigate}) {
    return GoRoute(
      path: SplashRoutePaths.splashScreen,
      name: SplashRoutePaths.splashScreen,
      pageBuilder: (BuildContext context, GoRouterState state) {
        return RouteAnimationManager.buildTransitionPage(
          state: state,
          child: BlocProvider(
            create: (BuildContext splashContext) => serviceLocator<SplashCubit>()..start(),
            child: SplashMain(child: SplashScreen(onNavigate: onNavigate)),
          ),
        );
      },
    );
  }
}
