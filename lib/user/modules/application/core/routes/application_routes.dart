import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/modules/application/core/controller/application_cubit.dart';
import 'package:shopping/user/modules/application/core/main/application_main.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';
import 'package:shopping/user/modules/application/core/routes/application_entry.dart';
import 'package:shopping/user/modules/application/features/basic_info/presentation/controller/basic_info_cubit.dart';
import 'package:shopping/user/modules/application/features/basic_info/presentation/screen/basic_info_screen.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/presentation/controller/at_least_one_location_cubit.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/presentation/screen/at_least_one_location_screen.dart';
import 'package:shopping/user/modules/application/features/home_layout/controller/home_layout_cubit.dart';
import 'package:shopping/user/modules/application/features/home_layout/screen/home_layout.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/map/screen/map_screen.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/search/screen/search_location_screen.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_cubit.dart';
import 'package:shopping/user/features/brands/presentation/screen/user_brands_screen.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_cubit.dart';
import 'package:shopping/user/features/cart/presentation/screen/cart_screen.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_parameters.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/screen/chat_screen.dart';
import 'package:shopping/user/features/conversations/presentation/screen/conversations_screen.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';
import 'package:shopping/user/features/favorite/presentation/controller/favorite_cubit.dart';
import 'package:shopping/user/features/favorite/presentation/screen/favorites_screen.dart';
import 'package:shopping/user/features/home/presentation/controller/home_cubit.dart';
import 'package:shopping/user/features/home/presentation/screen/home_screen.dart';

class ApplicationRoutes {
  static ShellRoute shell({required GetIt serviceLocator, required GlobalKey<NavigatorState> rootNavigatorKey, required AppNavigatorObserver rootNavigatorObserver}) {
    final GlobalKey<NavigatorState> homeBranchNavigatorKey = GlobalKey<NavigatorState>();
    final GlobalKey<NavigatorState> favoritesBranchNavigatorKey = GlobalKey<NavigatorState>();
    final GlobalKey<NavigatorState> conversationsBranchNavigatorKey = GlobalKey<NavigatorState>();

    final AppNavigatorObserver homeBranchObserver = AppNavigatorObserver();
    final AppNavigatorObserver favoritesBranchObserver = AppNavigatorObserver();
    final AppNavigatorObserver conversationsBranchObserver = AppNavigatorObserver();

    return ShellRoute(
      parentNavigatorKey: rootNavigatorKey,
      notifyRootObserver: true,
      pageBuilder: (BuildContext context, GoRouterState state, Widget child) {
        final Object? extra = state.extra;
        final Widget application = BlocProvider<ApplicationCubit>(
          lazy: false,
          create: (BuildContext providerContext) {
            // ShellRoute.extra changes with child navigation. The provider
            // keeps this initial session for the lifetime of the shell.
            if (extra is! ApplicationEntry) {
              throw StateError('The first Application route must provide an ApplicationEntry.');
            }

            return serviceLocator<ApplicationCubit>(param1: extra);
          },
          child: ApplicationMain(child: child),
        );
        return RouteAnimationManager.buildTransitionPage(state: state, animateIncomingPage: false, child: application);
      },
      routes: [
        GoRoute(
          path: ApplicationRoutePaths.basicInfoScreen,
          name: ApplicationRoutePaths.basicInfoScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final AuthenticatedApplicationEntry entry = state.extra as AuthenticatedApplicationEntry;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              animateIncomingPage: entry.animateIncomingPage,
              child: BlocProvider<BasicInfoCubit>(
                create: (BuildContext context) => serviceLocator<BasicInfoCubit>(param1: entry.user),
                child: BasicInfoScreen(rootNavigatorObserver: rootNavigatorObserver),
              ),
            );
          },
        ),
        GoRoute(
          path: ApplicationRoutePaths.atLeastOneLocationScreen,
          name: ApplicationRoutePaths.atLeastOneLocationScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final AuthenticatedApplicationEntry entry = state.extra as AuthenticatedApplicationEntry;
            final Widget screen = BlocProvider<AtLeastOneLocationCubit>(
              create: (BuildContext context) => serviceLocator<AtLeastOneLocationCubit>(param1: entry.user),
              child: AtLeastOneLocationScreen(rootNavigatorObserver: rootNavigatorObserver),
            );
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              animateIncomingPage: entry.animateIncomingPage,
              child: screen,
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: ApplicationRoutePaths.mapScreen,
          name: ApplicationRoutePaths.mapScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final Object? extra = state.extra;
            final Map<String, dynamic> map = extra is Map<String, dynamic>
                ? extra
                : const <String, dynamic>{};
            final LatLng? initialLocation = map['initialLocation'] as LatLng?;
            final bool dontUpdateRemotely =
                map['dontUpdateRemotely'] as bool? ?? false;
            final MapSelectionBoundaryEntity? selectionBoundary =
                map['selectionBoundary'] as MapSelectionBoundaryEntity?;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider<GoogleMapsCubit>(
                create: (BuildContext mapProviderContext) =>
                    serviceLocator<GoogleMapsCubit>(
                      param1: dontUpdateRemotely,
                      param2: selectionBoundary,
                    )..onCameraIdle(initialLocation: initialLocation),
                child: MapScreen(initialLocation: initialLocation),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: ApplicationRoutePaths.searchPlacesScreen,
          name: ApplicationRoutePaths.searchPlacesScreen,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              RouteAnimationManager.buildTransitionPage(
                state: state,
                child: BlocProvider<SearchLocationCubit>(
                  create: (BuildContext providerContext) =>
                      serviceLocator<SearchLocationCubit>(),
                  child: SearchLocationScreen(),
                ),
              ),
        ),
        StatefulShellRoute.indexedStack(
          notifyRootObserver: true,
          pageBuilder: (BuildContext context, GoRouterState state, StatefulNavigationShell navigationShell) {
            final Object? extra = state.extra;
            final bool animateIncomingPage = extra is ApplicationEntry ? extra.animateIncomingPage : true;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              animateIncomingPage: animateIncomingPage,
              child: BlocProvider<HomeLayoutCubit>(
                create: (BuildContext providerContext) => serviceLocator<HomeLayoutCubit>(),
                child: HomeLayout(navigationShell: navigationShell),
              ),
            );
          },
          branches: [
            StatefulShellBranch(
              navigatorKey: homeBranchNavigatorKey,
              observers: [homeBranchObserver],
              routes: [
                GoRoute(
                  path: ApplicationRoutePaths.homeScreen,
                  name: ApplicationRoutePaths.homeScreen,
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    final Object? extra = state.extra;
                    final bool animateIncomingPage = extra is ApplicationEntry ? extra.animateIncomingPage : true;
                    return RouteAnimationManager.buildTransitionPage(
                      state: state,
                      animateIncomingPage: animateIncomingPage,
                      child: BlocProvider<HomeCubit>(create: (BuildContext providerContext) => serviceLocator<HomeCubit>()..getHomeScreenData(), child: HomeScreen()),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: favoritesBranchNavigatorKey,
              observers: [favoritesBranchObserver],
              routes: [
                GoRoute(
                  path: ApplicationRoutePaths.favouriteScreen,
                  name: ApplicationRoutePaths.favouriteScreen,
                  pageBuilder: (BuildContext context, GoRouterState state) => RouteAnimationManager.buildTransitionPage(
                    state: state,
                    child: BlocProvider<FavoriteCubit>(create: (BuildContext providerContext) => serviceLocator<FavoriteCubit>()..getLikedItems(), child: FavoritesScreen()),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: conversationsBranchNavigatorKey,
              observers: [conversationsBranchObserver],
              routes: [
                GoRoute(
                  path: ApplicationRoutePaths.chatScreen,
                  name: ApplicationRoutePaths.chatScreen,
                  pageBuilder: (BuildContext context, GoRouterState state) => RouteAnimationManager.buildTransitionPage(
                    state: state,
                    child: BlocProvider<ConversationsCubit>(create: (BuildContext providerContext) => serviceLocator<ConversationsCubit>()..start(), child: const ConversationsScreen()),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: ApplicationRoutePaths.editProfileScreen,
          name: ApplicationRoutePaths.editProfileScreen,
          pageBuilder: (BuildContext context, GoRouterState state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider<EditProfileCubit>(create: (BuildContext providerContext) => serviceLocator<EditProfileCubit>()..start(), child: EditProfileScreen()),
          ),
        ),
        GoRoute(
          path: ApplicationRoutePaths.brandsScreen,
          name: ApplicationRoutePaths.brandsScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final PartitionEntity partitionEntity = state.extra as PartitionEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider<BrandsCubit>(
                create: (BuildContext providerContext) => serviceLocator<BrandsCubit>()..getBrands(partitionEntity: partitionEntity),
                child: UserBrandsScreen(partitionEntity: partitionEntity),
              ),
            );
          },
        ),
        GoRoute(
          path: ApplicationRoutePaths.brandItemsScreen,
          name: ApplicationRoutePaths.brandItemsScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final ItemsScreenParametersEntity itemsScreenParametersEntity = state.extra as ItemsScreenParametersEntity;
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider<BrandItemsCubit>(
                create: (BuildContext providerContext) => serviceLocator<BrandItemsCubit>()..getCategories(partitionId: itemsScreenParametersEntity.partitionId, brandEntity: itemsScreenParametersEntity.brandEntity),
                child: BrandItemsScreen(itemsScreenParametersEntity: itemsScreenParametersEntity),
              ),
            );
          },
        ),
        GoRoute(
          path: ApplicationRoutePaths.cartScreen,
          name: ApplicationRoutePaths.cartScreen,
          pageBuilder: (BuildContext context, GoRouterState state) => RouteAnimationManager.buildTransitionPage(
            state: state,
            child: BlocProvider<CartCubit>(create: (BuildContext providerContext) => serviceLocator<CartCubit>()..start(), child: CartScreen()),
          ),
        ),
        GoRoute(
          path: ApplicationRoutePaths.chatDetailsScreen,
          name: ApplicationRoutePaths.chatDetailsScreen,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final ChatParameters chatParameters = state.extra is ChatParameters ? state.extra as ChatParameters : ChatParameters(conversationId: state.uri.queryParameters['id'] ?? '');
            return RouteAnimationManager.buildTransitionPage(
              state: state,
              child: BlocProvider<ChatCubit>(
                create: (BuildContext providerContext) => serviceLocator<ChatCubit>(param1: chatParameters)..start(),
                child: const ChatScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}
