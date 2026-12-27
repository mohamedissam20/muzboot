import '../../../../core/router/route_paths.dart';

import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';

class ApplicationRoutePaths {
  static const String basicInfoScreen = '/basicInfoScreen';
  static const String atLeastOneLocationScreen = '/atLeastOneLocationScreen';
  static const String mapScreen = '/mapScreen';
  static const String searchPlacesScreen = '/searchPlacesScreen';

  static String destinationForUser(AuthenticationUserEntity user) {
    if (user.isAnonymous) return homeScreen;
    if (!user.remotePreferences.basicInfoSkipped) return basicInfoScreen;
    if (!user.remotePreferences.atLeastOneLocationSkipped) {
      return atLeastOneLocationScreen;
    }
    return homeScreen;
  }

  static const String homeScreen = RoutePaths.homeScreen;
  static const String favouriteScreen = RoutePaths.favouriteScreen;
  static const String editProfileScreen = RoutePaths.editProfileScreen;
  static const String brandsScreen = RoutePaths.brandsScreen;
  static const String brandItemsScreen = RoutePaths.brandItemsScreen;
  static const String cartScreen = RoutePaths.cartScreen;
  static const String chatScreen = RoutePaths.chatScreen;
  static const String chatDetailsScreen = RoutePaths.chatDetailsScreen;
}
