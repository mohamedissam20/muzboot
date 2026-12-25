import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/modules/application/core/controller/application_cubit.dart';
import 'package:shopping/user/modules/application/core/main/application_main.dart';

import '../../../../core/entities_and_models/authentication_user_entity.dart';
import '../../../../core/router/animations/route_animation_manager.dart';
import '../../../../core/router/app_navigator_observer.dart';

class ApplicationRoutes {
  static ShellRoute shell({required GetIt serviceLocator, required GlobalKey<NavigatorState> rootNavigatorKey, required AppNavigatorObserver rootNavigatorObserver}) => ShellRoute(
    parentNavigatorKey: rootNavigatorKey,
    notifyRootObserver: true,
    pageBuilder: (BuildContext context, GoRouterState state, Widget child) {
      final Object authenticationUserEntity = state.extra as AuthenticationUserEntity;
      return RouteAnimationManager.buildTransitionPage(
        state: state,
        child: BlocProvider(
          create: (BuildContext providerContext) => serviceLocator<ApplicationCubit>(param1: authenticationUserEntity),
          child: ApplicationMain(child: child),
        ),
      );
    },
    routes: [

    ],
  );
}
