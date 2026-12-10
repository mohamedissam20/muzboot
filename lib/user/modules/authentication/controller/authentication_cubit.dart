import 'package:flutter_bloc/flutter_bloc.dart';

import 'authentication_states.dart';

class AuthenticationCubit extends Cubit<AuthenticationStates> {
  AuthenticationCubit() : super(AuthenticationInitial());
}
