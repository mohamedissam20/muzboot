import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';

import 'authentication_states.dart';

import '../../../core/router/route_paths.dart';

class AuthenticationCubit extends Cubit<AuthenticationStates> {
  AuthenticationCubit() : super(AuthenticationStates.initial());

  String successLoginDestinationFromRememberMeOfFromRegister({required AuthenticationUserEntity user}) {
    if (!user.remotePreferences.basicInfoSkipped) {
      return RoutePaths.basicInfoScreen;
    } else if (!user.remotePreferences.atLeastOneLocationSkipped) {
      return RoutePaths.atLeastOneLocationScreen;
    } else {
      return RoutePaths.authenticationTestResultScreen;
    }
  }
}
