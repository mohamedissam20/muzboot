import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/text_form_fields/age/cubit/age_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/gender_type.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/save_basic_info_use_case.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/skip_basic_info_use_case.dart';

import 'basic_info_states.dart';

class BasicInfoCubit extends Cubit<BasicInfoStates> {
  final AuthenticationUserEntity authenticationUserEntity;
  final NameFormFieldCubit firstnameCubit;
  final NameFormFieldCubit lastnameCubit;
  final AgeFormFieldCubit ageCubit;
  final GlobalKey<FormState> genderFormKey = GlobalKey<FormState>();
  final SaveBasicInfoUseCase saveBasicInfoUseCase;
  final SkipBasicInfoUseCase skipBasicInfoUseCase;
  CancelToken? requestCancelToken;

  BasicInfoCubit({
    required this.authenticationUserEntity,
    required this.firstnameCubit,
    required this.lastnameCubit,
    AgeFormFieldCubit? ageCubit,
    required this.saveBasicInfoUseCase,
    required this.skipBasicInfoUseCase,
  }) : ageCubit = ageCubit ?? AgeFormFieldCubit(),
       super(BasicInfoStates.initial());

  @override
  void emit(BasicInfoStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    requestCancelToken?.cancel();
    requestCancelToken = null;
    await firstnameCubit.close();
    await lastnameCubit.close();
    await ageCubit.close();
    await super.close();
  }

  void selectGender(GenderType? gender) {
    if (isClosed || state.isLoading) return;
    emit(state.copyWith(gender: gender, clearError: true));
  }

  Future<void> save() async {
    if (isClosed || state.isLoading || !validateForm()) return;

    final int? age = int.tryParse(ageCubit.controller.text.trim());
    final GenderType? gender = state.gender;
    if (age == null || age < 1 || age > 120) {
      emit(state.copyWith(errorMessage: 'Enter an age between 1 and 120.'));
      return;
    }
    if (gender == null) {
      genderFormKey.currentState?.validate();
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true));
    requestCancelToken?.cancel();
    requestCancelToken = CancelToken();

    final Either<Failure, Unit> result;
    try {
      result = await saveBasicInfoUseCase.call(
        firstname: firstnameCubit.controller.text.trim(),
        lastname: lastnameCubit.controller.text.trim(),
        age: age,
        gender: gender,
        cancelToken: requestCancelToken!,
      );
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (isClosed) return;
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a basic-information save failure'),
      );
      emit(state.copyWith(isLoading: false, errorMessage: failure.message));
      return;
    }

    result.getOrElse(
      () => throw StateError('Expected a basic-information save result'),
    );
    complete();
  }

  Future<void> skip() async {
    if (isClosed || state.isLoading) return;

    emit(state.copyWith(isLoading: true, clearError: true));
    requestCancelToken?.cancel();
    requestCancelToken = CancelToken();

    final Either<Failure, Unit> result;
    try {
      result = await skipBasicInfoUseCase.call(
        cancelToken: requestCancelToken!,
      );
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (isClosed) return;
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a basic-information skip failure'),
      );
      emit(state.copyWith(isLoading: false, errorMessage: failure.message));
      return;
    }

    result.getOrElse(
      () => throw StateError('Expected a basic-information skip result'),
    );
    complete();
  }

  bool validateForm() {
    final bool firstnameValid =
        firstnameCubit.formKey.currentState?.validate() ?? false;
    final bool lastnameValid =
        lastnameCubit.formKey.currentState?.validate() ?? false;
    final bool ageValid = ageCubit.formKey.currentState?.validate() ?? false;
    final bool genderValid = genderFormKey.currentState?.validate() ?? false;
    if (!firstnameValid) firstnameCubit.onSubmitInvalidForm();
    if (!lastnameValid) lastnameCubit.onSubmitInvalidForm();
    if (!ageValid) ageCubit.onSubmitInvalidForm();
    if (!genderValid) {
      emit(state.copyWith(genderShakeRevision: state.genderShakeRevision + 1));
    }
    return firstnameValid &&
        lastnameValid &&
        ageValid &&
        genderValid &&
        !isClosed;
  }

  void complete() {
    emit(
      BasicInfoCompleted(
        authenticationUserEntity: authenticationUserEntity.copyWith(
          remotePreferences: authenticationUserEntity.remotePreferences
              .copyWith(basicInfoSkipped: true),
        ),
      ),
    );
  }
}
