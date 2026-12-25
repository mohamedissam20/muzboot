import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/modules/application/core/controller/application_states.dart';

class ApplicationCubit extends Cubit<ApplicationStates> {
  ApplicationCubit() : super(const ApplicationStates());


}
