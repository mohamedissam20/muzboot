import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';

import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';

import 'authentication_states.dart';

class AuthenticationCubit extends Cubit<AuthenticationStates> {
  AuthenticationCubit() : super(AuthenticationStates.initial());

  String successLoginDestinationFromRememberMeOfFromRegister({
    required AuthenticationUserEntity user,
  }) {
    return ApplicationRoutePaths.destinationForUser(user);
  }
}
