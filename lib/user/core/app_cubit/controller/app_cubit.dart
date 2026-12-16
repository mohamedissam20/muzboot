import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/logout_use_case.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_presence_use_case.dart';
import 'app_states.dart';
import 'handlers/clean_favorites_screen_handler.dart';
import 'handlers/like_and_unlike_handler.dart';
import 'handlers/logout_handler.dart';
import 'handlers/theme_handler.dart';
import 'handlers/update_user_data_handler.dart';
import 'handlers/user_presence_handler.dart';

class AppCubit extends Cubit<AppStates> {
  final LikeUseCase likeUseCase;
  final UnlikeUseCase unlikeUseCase;
  final LogoutUseCase logoutUseCase;

  final bool initialIsDarkTheme;
  final bool initialIsPhoneWidth;

  late final ThemeHandler themeHandler;
  late final LikeAndUnlikeHandler likeAndUnlikeHandler;
  late final CleanFavoritesScreenHandler cleanFavoritesScreenHandler;
  late final UpdateUserDataHandler updateUserDataHandler;
  late final LogoutHandler logoutHandler;
  late final UserPresenceHandler userPresenceHandler;
  int tokenFailureEventId = 0;

  AppCubit({
    required this.likeUseCase,
    required this.unlikeUseCase,
    required this.logoutUseCase,
    required UpdatePresenceUseCase updatePresenceUseCase,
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
    logoutHandler = LogoutHandler(
      this,
      logoutUseCase: logoutUseCase,
    );
    userPresenceHandler = UserPresenceHandler(
      updatePresenceUseCase: updatePresenceUseCase,
    );
  }

  @override
  void emit(AppStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    await userPresenceHandler.dispose();
    likeAndUnlikeHandler.dispose();
    logoutHandler.dispose();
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

  Future<String?> logout({bool forceAuthenticationOnFailure = false}) =>
      logoutHandler.logout(
        forceAuthenticationOnFailure: forceAuthenticationOnFailure,
      );

  void tokenRefreshFailed({required Failure failure}) {
    if (isClosed || state is TokenFailedState) return;

    tokenFailureEventId++;
    emit(
      TokenFailedState(
        previousState: state,
        failure: failure,
        eventId: tokenFailureEventId,
      ),
    );
  }

  Future<void> setPresenceUserId(String? userId) =>
      userPresenceHandler.setUserId(userId);

  Future<void> setPresenceForeground(bool isForeground) =>
      userPresenceHandler.setForeground(isForeground);
}
