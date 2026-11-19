// import 'package:cupertino_ui/cupertino_ui.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:shopping/admin/features/add_offer/screen/add_offer_screen.dart';
// import 'package:shopping/admin/features/add_product/presentation/screen/add_product_screen.dart';
// import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_cubit.dart';
// import 'package:shopping/admin/features/create_brand/presentation/screen/create_brand_screen.dart';
// import 'package:shopping/admin/features/home.dart';
// import 'package:shopping/admin/features/set_delivery_zones/controller/set_delivery_zones_cubit.dart';
// import 'package:shopping/admin/features/set_delivery_zones/controller/set_delivery_zones_states.dart';
// import 'package:shopping/admin/features/set_delivery_zones/screen/set_delivery_zones_screen.dart';
// import 'package:shopping/admin/features/submit_offer/presentation/controller/submit_offer_cubit.dart';
// import 'package:shopping/admin/features/submit_offer/presentation/screen/submit_offer_screen.dart';
// import 'package:shopping/admin/injection_container.dart' as admin_di;
// import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
// import '../../user/features/brand_items/domain/entities/items_screen_parameters_entity.dart';
// import '../../user/core/features/email_check_and_send_verification/presentation/check_email/controller/check_email_cubit.dart';
// import '../../user/core/features/email_check_and_send_verification/presentation/check_email/screen/check_mail_screen.dart';
// import '../../user/core/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
// import '../../user/core/features/google_maps/presentation/map/screen/map_screen.dart';
// import '../../user/core/features/google_maps/presentation/search/controller/search_location_cubit.dart';
// import '../../user/core/features/google_maps/presentation/search/screen/search_location_screen.dart';
// import '../../user/core/features/phone_check_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';
// import '../../user/core/features/phone_check_and_send_verification/presentation/check_phone/screen/check_phone_screen.dart';
// import '../features/add_offer/controller/add_offer_cubit.dart';
// import '../features/add_product/presentation/controller/add_product_cubit.dart';
// import '../features/submit_offer/domain/entity/submit_offer_screen_entity.dart';

// class Routes {
//   static const String homeScreen = "/homeScreen";
//   static const String addProductScreen = "/addProductScreen";
//   static const String addOfferScreen = "/addOfferScreen";
//   static const String submitOfferScreen = "/submitOfferScreen";
//   static const String createBrandScreen = "/createBrandScreen";
//   static const String mapScreen = "/mapScreen";
//   static const String searchPlacesScreen = "/searchPlacesScreen";
//   static const String setDeliveryZonesScreen = "/setDeliveryZonesScreen";
//   static const String checkPhoneScreen = "/checkPhoneScreen";
//   static const String checkEmailScreen = "/checkEmailScreen";

//   static GoRouter router = GoRouter(
//     initialLocation: homeScreen,
//     routes: [
//       GoRoute(
//         path: homeScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 1900),
//             key: state.pageKey,
//             child: Home(),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//       GoRoute(
//         path: addProductScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           final ItemsScreenParametersEntity itemsScreenParametersEntity =
//               state.extra as ItemsScreenParametersEntity;
//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 1900),
//             key: state.pageKey,
//             child: BlocProvider(
//               create: (_) => admin_di.sl<AddProductCubit>()
//                 ..start(
//                   itemsScreenParametersEntity: itemsScreenParametersEntity,
//                 ),
//               child: AddProductPage(
//                 itemsScreenParametersEntity: itemsScreenParametersEntity,
//               ),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//       GoRoute(
//         path: addOfferScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           final ItemsScreenParametersEntity itemsScreenParametersEntity =
//               state.extra as ItemsScreenParametersEntity;
//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 1900),
//             key: state.pageKey,
//             child: BlocProvider(
//               create: (_) => admin_di.sl<AddOfferCubit>()
//                 ..getCategories(
//                   partitionId: itemsScreenParametersEntity.partitionId,
//                   brandEntity: itemsScreenParametersEntity.brandEntity,
//                 ),
//               child: AddOfferScreen(
//                 itemsScreenParametersEntity: itemsScreenParametersEntity,
//               ),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//       GoRoute(
//         path: submitOfferScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           final SubmitOfferScreenEntity submitOfferScreenEntity =
//               state.extra as SubmitOfferScreenEntity;
//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 1900),
//             key: state.pageKey,
//             child: BlocProvider(
//               create: (_) => admin_di.sl<SubmitOfferCubit>()
//                 ..start(
//                   partitionId: submitOfferScreenEntity
//                       .itemsScreenParametersEntity
//                       .partitionId,
//                   brandId: submitOfferScreenEntity
//                       .itemsScreenParametersEntity
//                       .brandEntity
//                       .brandName,
//                   selectedOfferProducts:
//                       submitOfferScreenEntity.selectedProducts,
//                 ),
//               child: SubmitOfferScreen(
//                 submitOfferScreenEntity: submitOfferScreenEntity,
//               ),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//       GoRoute(
//         path: createBrandScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           final PartitionEntity partitionEntity =
//               state.extra as PartitionEntity;
//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 1900),
//             key: state.pageKey,
//             child: BlocProvider(
//               create: (_) => admin_di.sl<CreateBrandCubit>(),
//               child: CreateBrandScreen(partitionEntity: partitionEntity),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//       GoRoute(
//         path: mapScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           final Map<String, dynamic> map = state.extra as Map<String, dynamic>;
//           final LatLng? initialLocation = map['initialLocation'] as LatLng?;
//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 300),
//             key: state.pageKey,
//             child: BlocProvider(
//               create: (_) =>
//                   admin_di.sl<GoogleMapsCubit>()
//                     ..onCameraIdle(initialLocation: initialLocation),
//               child: MapScreen(initialLocation: initialLocation),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//       GoRoute(
//         path: searchPlacesScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 300),
//             key: state.pageKey,
//             child: BlocProvider(
//               create: (_) => admin_di.sl<SearchLocationCubit>(),
//               child: SearchLocationScreen(),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//       GoRoute(
//         path: setDeliveryZonesScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           LatLng initialLocation;
//           List<DeliveryZone> initialZones = const [];

//           final extra = state.extra;
//           if (extra is LatLng) {
//             initialLocation = extra;
//           } else if (extra is Map<String, dynamic>) {
//             initialLocation =
//                 (extra['initialLocation'] as LatLng?) ?? const LatLng(0, 0);
//             final zones = extra['deliveryZones'];
//             if (zones is List<DeliveryZone>) {
//               initialZones = zones;
//             }
//           } else {
//             initialLocation = const LatLng(0, 0);
//           }

//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 300),
//             key: state.pageKey,
//             child: BlocProvider(
//               create: (_) {
//                 final cubit = admin_di.sl<SetDeliveryZonesCubit>();
//                 cubit.initializeZones(initialZones);
//                 cubit.onCameraIdle(initialLocation: initialLocation);
//                 return cubit;
//               },
//               child: SetDeliveryZonesScreen(),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//       GoRoute(
//         path: checkPhoneScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           final phone = state.extra as String;
//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 300),
//             key: state.pageKey,
//             child: BlocProvider(
//               create: (_) =>
//                   admin_di.sl<CheckPhoneCubit>()..sendMessage(phone: phone),
//               child: CheckPhoneScreen(phone: phone),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//       GoRoute(
//         path: checkEmailScreen,
//         pageBuilder: (BuildContext context, GoRouterState state) {
//           final model = state.extra as EmailParametersModel;
//           return CustomTransitionPage(
//             name: state.matchedLocation,
//             fullscreenDialog: false,
//             transitionDuration: const Duration(milliseconds: 300),
//             key: state.pageKey,
//             child: BlocProvider(
//               create: (_) =>
//                   admin_di.sl<CheckMailCubit>()
//                     ..sendMessage(email: model.email),
//               child: CheckMailScreen(emailParametersModel: model),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//                   final slideIn =
//                       Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(animation);

//                   final slideOut =
//                       Tween<Offset>(
//                             begin: Offset.zero,
//                             end: const Offset(-1, 0),
//                           )
//                           .chain(CurveTween(curve: Curves.easeInOut))
//                           .animate(secondaryAnimation);

//                   return SlideTransition(
//                     position: slideIn,
//                     child: SlideTransition(position: slideOut, child: child),
//                   );
//                 },
//           );
//         },
//       ),
//     ],
//   );
// }
