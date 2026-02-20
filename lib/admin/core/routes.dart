import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/admin/features/add_offer/presentation/screen/add_offer_screen.dart';
import 'package:shopping/admin/features/add_product/presentation/screen/add_product_screen.dart';
import 'package:shopping/admin/features/home.dart';
import 'package:shopping/admin/features/submit_offer/presentation/controller/submit_offer_cubit.dart';
import 'package:shopping/admin/features/submit_offer/presentation/screen/submit_offer_screen.dart';
import 'package:shopping/admin/injection_container.dart' as admin_di;
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_product_with_real_products_values.dart';
import '../../shared/shared_entities_and_models/items_screen_parameters/items_screen_parameters_entity.dart';
import '../features/add_offer/presentation/controller/add_offer_cubit.dart';
import '../features/add_product/presentation/controller/add_product_cubit.dart';

class Routes{

  static const String homeScreen = "/homeScreen";
  static const String addProductScreen = "/addProductScreen";
  static const String addOfferScreen = "/addOfferScreen";
  static const String submitOfferScreen = "/submitOfferScreen";

  static GoRouter router = GoRouter(
    initialLocation: homeScreen,
    routes: [
      GoRoute(
        path: homeScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return CustomTransitionPage(
            name: state.matchedLocation,
            fullscreenDialog: false,
            transitionDuration: const Duration(milliseconds: 1900),
            key: state.pageKey,
            child: Home(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {

              final slideIn = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeInOut))
                  .animate(animation);

              final slideOut = Tween<Offset>(begin: Offset.zero, end: const Offset(-1, 0))
                  .chain(CurveTween(curve: Curves.easeInOut))
                  .animate(secondaryAnimation);

              return SlideTransition(
                position: slideIn,
                child: SlideTransition(
                  position: slideOut,
                  child: child,
                ),
              );
            },
          );
        },
      ),
      GoRoute(
        path: addProductScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final ItemsScreenParametersEntity itemsScreenParametersEntity = state.extra as ItemsScreenParametersEntity;
          return CustomTransitionPage(
            name: state.matchedLocation,
            fullscreenDialog: false,
            transitionDuration: const Duration(milliseconds: 1900),
            key: state.pageKey,
            child: BlocProvider(
              create: (_)=>admin_di.sl<AddProductCubit>()..start(itemsScreenParametersEntity: itemsScreenParametersEntity),
              child: AddProductPage(itemsScreenParametersEntity: itemsScreenParametersEntity,),
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {

              final slideIn = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeInOut))
                  .animate(animation);

              final slideOut = Tween<Offset>(begin: Offset.zero, end: const Offset(-1, 0))
                  .chain(CurveTween(curve: Curves.easeInOut))
                  .animate(secondaryAnimation);

              return SlideTransition(
                position: slideIn,
                child: SlideTransition(
                  position: slideOut,
                  child: child,
                ),
              );
            },
          );
        },
      ),
      GoRoute(
        path: addOfferScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final ItemsScreenParametersEntity itemsScreenParametersEntity = state.extra as ItemsScreenParametersEntity;
          return CustomTransitionPage(
            name: state.matchedLocation,
            fullscreenDialog: false,
            transitionDuration: const Duration(milliseconds: 1900),
            key: state.pageKey,
            child: BlocProvider(
              create: (_)=>admin_di.sl<AddOfferCubit>()..getCategories(partitionId: itemsScreenParametersEntity.partitionId, brandEntity: itemsScreenParametersEntity.brandEntity),
              child: AddOfferScreen(itemsScreenParametersEntity: itemsScreenParametersEntity,),
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {

              final slideIn = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeInOut))
                  .animate(animation);

              final slideOut = Tween<Offset>(begin: Offset.zero, end: const Offset(-1, 0))
                  .chain(CurveTween(curve: Curves.easeInOut))
                  .animate(secondaryAnimation);

              return SlideTransition(
                position: slideIn,
                child: SlideTransition(
                  position: slideOut,
                  child: child,
                ),
              );
            },
          );
        },
      ),
      GoRoute(
        path: submitOfferScreen,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final List<OfferProductWithRealProductsValues> selectedProducts = state.extra as List<OfferProductWithRealProductsValues>;
          return CustomTransitionPage(
            name: state.matchedLocation,
            fullscreenDialog: false,
            transitionDuration: const Duration(milliseconds: 1900),
            key: state.pageKey,
            child: BlocProvider(
              create: (_)=>admin_di.sl<SubmitOfferCubit>(),
              child: SubmitOfferScreen(selectedProducts: selectedProducts),
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {

              final slideIn = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeInOut))
                  .animate(animation);

              final slideOut = Tween<Offset>(begin: Offset.zero, end: const Offset(-1, 0))
                  .chain(CurveTween(curve: Curves.easeInOut))
                  .animate(secondaryAnimation);

              return SlideTransition(
                position: slideIn,
                child: SlideTransition(
                  position: slideOut,
                  child: child,
                ),
              );
            },
          );
        },
      ),
    ],
  );
}