import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'app_states.dart';
import 'handlers/clean_favorites_screen_handler.dart';
import 'handlers/like_and_unlike_handler.dart';
import 'handlers/logout_handler.dart';
import 'handlers/theme_handler.dart';
import 'handlers/update_user_data_handler.dart';

class AppCubit extends Cubit<AppStates> {
  final LikeUseCase likeUseCase;
  final UnlikeUseCase unlikeUseCase;

  final bool initialIsDarkTheme;
  final bool initialIsPhoneWidth;

  late final ThemeHandler themeHandler;
  late final LikeAndUnlikeHandler likeAndUnlikeHandler;
  late final CleanFavoritesScreenHandler cleanFavoritesScreenHandler;
  late final UpdateUserDataHandler updateUserDataHandler;
  late final LogoutHandler logoutHandler;

  AppCubit({
    required this.likeUseCase,
    required this.unlikeUseCase,
    required this.initialIsDarkTheme,
    required this.initialIsPhoneWidth,
  }) : super(
         AppStates.initial(
           isDarkTheme: initialIsDarkTheme,
           isPhoneWidth: initialIsPhoneWidth,
         ),
       ) {
    themeHandler = ThemeHandler(this);
    likeAndUnlikeHandler = LikeAndUnlikeHandler(
      this,
      likeUseCase: likeUseCase,
      unlikeUseCase: unlikeUseCase,
    );
    cleanFavoritesScreenHandler = CleanFavoritesScreenHandler(this);
    updateUserDataHandler = UpdateUserDataHandler(this);
    logoutHandler = LogoutHandler(this);
  }

  @override
  void emit(AppStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close()async {
    likeAndUnlikeHandler.dispose();
    await super.close();
  }

  // --- Forwarding Methods to Handlers ---

  void brightnessToggle() => themeHandler.brightnessToggle();

  Future<void> like({required ProductEntity item}) =>
      likeAndUnlikeHandler.like(item: item);

  Future<void> unlike({required ProductEntity item}) =>
      likeAndUnlikeHandler.unlike(item: item);

  void cleanFavoritesScreen() =>
      cleanFavoritesScreenHandler.cleanFavoritesScreen();

  void setUserLocation({
    required String writtenLocation,
    required LatLng latLng,
  }) => updateUserDataHandler.setUserLocation(
    writtenLocation: writtenLocation,
    latLng: latLng,
  );

  void setNameAndImage({
    required String firstname,
    required String lastname,
    required String? image,
  }) => updateUserDataHandler.setNameAndImage(
    firstname: firstname,
    lastname: lastname,
    image: image,
  );

  void clearAppData() => updateUserDataHandler.clearAppData();

  Future<void> logout() => logoutHandler.logout();
}
