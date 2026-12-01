import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/handlers/profile_setup_handler.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_states.dart';

class ProfileSetupCubit extends Cubit<ProfileSetupStates> {
  late final ProfileSetupHandler profileSetupHandler;

  ProfileSetupCubit({
    required CompleteMyProfileUseCase completeMyProfileUseCase,
  }) : super(const ProfileSetupInitial()) {
    profileSetupHandler = ProfileSetupHandler(
      cubit: this,
      completeMyProfileUseCase: completeMyProfileUseCase,
    );
  }

  Future<void> completeProfile({required ProfileSetupInputEntity input}) =>
      profileSetupHandler.completeProfile(input: input);

  void emitWorking() => emit(const ProfileSetupWorking());

  void emitFailure({required String message}) =>
      emit(ProfileSetupFailure(message: message));

  void emitCompleted({required ProfileSetupCompleted state}) => emit(state);

  @override
  Future<void> close() async {
    profileSetupHandler.dispose();
    await super.close();
  }
}
