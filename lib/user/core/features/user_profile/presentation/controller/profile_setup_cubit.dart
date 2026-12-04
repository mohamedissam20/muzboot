import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/handlers/profile_setup_handler.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_states.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';

class ProfileSetupCubit extends Cubit<ProfileSetupState> {
  final NameFormFieldCubit nameFormFieldCubit;
  late final ProfileSetupHandler profileSetupHandler;

  ProfileSetupCubit({
    required CompleteMyProfileUseCase completeMyProfileUseCase,
    required this.nameFormFieldCubit,
  }) : super(ProfileSetupState.initial()) {
    profileSetupHandler = ProfileSetupHandler(
      cubit: this,
      completeMyProfileUseCase: completeMyProfileUseCase,
    );
  }

  void initialize({
    required String? fullName,
    required double? homeLatitude,
    required double? homeLongitude,
  }) {
    if (fullName != null) nameFormFieldCubit.controller.text = fullName;
    if (homeLatitude != null && homeLongitude != null) {
      emit(
        state.copyWith(
          homeLatitude: homeLatitude,
          homeLongitude: homeLongitude,
        ),
      );
    }
  }

  void setHomeLocation({required double latitude, required double longitude}) {
    emit(
      state.copyWith(
        homeLatitude: latitude,
        homeLongitude: longitude,
        status: ProfileSetupStatus.initial,
      ),
    );
  }

  void setProfileImage({
    required String imagePath,
    required String imageMimeType,
  }) {
    emit(
      state.copyWith(
        imagePath: imagePath,
        imageMimeType: imageMimeType,
        status: ProfileSetupStatus.initial,
      ),
    );
  }

  Future<void> completeProfile() => profileSetupHandler.completeProfile();

  void emitWorking() {
    emit(
      state.copyWith(
        status: ProfileSetupStatus.working,
        clearCompletedProfile: true,
      ),
    );
  }

  void emitFailure() =>
      emit(state.copyWith(status: ProfileSetupStatus.failure));

  void emitCompleted({required CompletedUserProfileEntity profile}) {
    emit(
      state.copyWith(
        status: ProfileSetupStatus.completed,
        completedProfile: profile,
      ),
    );
  }

  @override
  Future<void> close() async {
    profileSetupHandler.dispose();
    await super.close();
    await nameFormFieldCubit.close();
  }
}
