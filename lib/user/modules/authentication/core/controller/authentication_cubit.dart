import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user_entity.dart';

import 'package:shopping/user/core/router/route_paths.dart';

import 'authentication_states.dart';

class AuthenticationCubit extends Cubit<AuthenticationStates> {
  AuthenticationCubit() : super(AuthenticationStates.initial());

  String successLoginDestinationFromRememberMeOfFromRegister({required AuthenticationUserEntity user}) {
    if (!user.remotePreferences.basicInfoSkipped) {
      return RoutePaths.basicInfoScreen;
    } else if (!user.remotePreferences.atLeastOneLocationSkipped) {
      return RoutePaths.atLeastOneLocationScreen;
    } else {
      return RoutePaths.homeScreen;
    }
  }
}
