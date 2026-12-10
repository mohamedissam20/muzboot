import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/admin/features/create_brand/domain/use_cases/create_brand_use_case.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/admin/features/set_delivery_zones/controller/set_delivery_zones_states.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
// import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/core/text_form_fields/price/cubit/price_form_field_cubit.dart';
import '../../../../../user/core/components/toast.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import 'package:shopping/user/core/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/admin/injection_container.dart' as admin_di;
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';

// import '../../../../../user/core/text_form_fields/unique_email_form_field/controller/unique_email_form_field_cubit.dart';
import '../../../../../user/core/text_form_fields/unique_phone_form_field/cubit/unique_phone_form_field_cubit.dart';
import '../../../../../user/core/text_form_fields/unique_phone_form_field/cubit/unique_phone_form_field_states.dart';

class CreateBrandCubit extends Cubit<CreateBrandStates> {
  final CreateBrandUseCase createBrandUseCase;

  CreateBrandCubit({required this.createBrandUseCase})
    : super(CreateBrandStates.initial()) {
    brandPhoneCubit.stream.listen(phoneStateListener);
    brandPhoneCubit.controller.addListener(phoneControllerListener);
    // brandEmailCubit.controller.addListener(emailControllerListener);
  }

  CancelToken? createBrandCancelToken;

  @override
  Future<void> close() {
    createBrandCancelToken?.cancel();
    passwordCubit.close();
    confirmPasswordCubit.close();
    return super.close();
  }

  @override
  void emit(CreateBrandStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  final ConditionalNameFormFieldCubit brandNameCubit = admin_di
      .sl<ConditionalNameFormFieldCubit>();
  // final UniqueEmailFormFieldCubit brandEmailCubit = admin_di
  //     .sl<UniqueEmailFormFieldCubit>();
  List<String> verifiedEmails = [];
  final UniquePhoneFormFieldCubit brandPhoneCubit = admin_di
      .sl<UniquePhoneFormFieldCubit>();
  List<String> verifiedPhones = [];
  final PasswordFormFieldCubit passwordCubit = admin_di
      .sl<PasswordFormFieldCubit>();
  final PasswordFormFieldCubit confirmPasswordCubit = admin_di
      .sl<PasswordFormFieldCubit>();
  final PriceFormFieldCubit brandDeliveryFeeCubit = admin_di
      .sl<PriceFormFieldCubit>();

  final TextEditingController brandDescriptionController =
      TextEditingController();

  bool deliveryTimeFromShake = false;
  bool deliveryTimeToShake = false;
  bool deliveryZonesShake = false;
  bool locationShake = false;
  bool verifyPhoneButtonShake = false;
  bool verifyEmailButtonShake = false;
  bool mainImageShake = false;
  bool coverImageShake = false;

  LatLng? brandLocation;

  void selectLocation({
    required LatLng selectedLocation,
    required String selectedTextLocation,
  }) {
    brandLocation = selectedLocation;
    emit(
      state.copyWith(
        locationSuccessColor: true,
        userTextLocation: selectedTextLocation,
      ),
    );
  }

  void submitWithUnselectedLocation() {
    locationShake = true;
    emit(state.copyWith(locationSuccessColor: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      locationShake = false;
    });
  }

  void setMainImage({File? file}) {
    emit(
      state.copyWith(
        mainImage: file,
        mainImageSuccessColor: file != null ? true : false,
      ),
    );
  }

  void setCoverImage({File? file}) {
    emit(
      state.copyWith(
        coverImage: file,
        coverImageSuccessColor: file != null ? true : false,
      ),
    );
  }

  Future<void> onSubmitWithoutMainPhoto() async {
    mainImageShake = true;
    emit(state.copyWith(mainImageSuccessColor: false, submitting: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mainImageShake = false;
    });
  }

  Future<void> onSubmitWithoutCoverPhoto() async {
    coverImageShake = true;
    emit(state.copyWith(coverImageSuccessColor: false, submitting: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      coverImageShake = false;
    });
  }

  void setDeliveryTimeFrom(num value) {
    if (state.deliveryTimeTo != null && value > state.deliveryTimeTo!) {
      emit(
        state.copyWith(
          deliveryTimeFrom: value,
          deliveryTimeTo: value + 5,
          deliveryTimeFromSuccessColor: true,
          deliveryTimeToSuccessColor: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          deliveryTimeFrom: value,
          deliveryTimeFromSuccessColor: true,
        ),
      );
    }
  }

  void setDeliveryTimeTo(num value) {
    emit(
      state.copyWith(deliveryTimeTo: value, deliveryTimeToSuccessColor: true),
    );
  }

  void setDeliveryZones({required List<DeliveryZone> zones}) {
    emit(
      state.copyWith(
        deliveryZones: zones,
        deliveryZonesSuccessColor: zones.isNotEmpty,
      ),
    );
  }

  void submitWithUnselectedDeliveryTimeFrom() {
    deliveryTimeFromShake = true;
    emit(state.copyWith(deliveryTimeFromSuccessColor: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      deliveryTimeFromShake = false;
    });
  }

  void submitWithUnselectedDeliveryTimeTo() {
    deliveryTimeToShake = true;
    emit(state.copyWith(deliveryTimeToSuccessColor: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      deliveryTimeToShake = false;
    });
  }

  void submitWithUnselectedDeliveryZones() {
    deliveryZonesShake = true;
    emit(state.copyWith(deliveryZonesSuccessColor: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      deliveryZonesShake = false;
    });
  }

  void phoneStateListener(UniquePhoneFormFieldStates phoneState) {
    setPhoneButtonIfAnyPhoneChangeHappened();
  }

  void phoneControllerListener() {
    setPhoneButtonIfAnyPhoneChangeHappened();
  }

  void setPhoneButtonIfAnyPhoneChangeHappened() {
    if (!verifiedPhones.contains(brandPhoneCubit.theCompletePhoneNumber)) {
      emit(state.copyWith(verifyingPhoneState: VerifyingStates.notVerified));
    } else {
      emit(state.copyWith(verifyingPhoneState: VerifyingStates.verified));
    }
  }

  Future<void> verifyPhone() async {
    final Either<Failure, bool> availabilityResult = await brandPhoneCubit
        .isPhoneExists(
          startLoading: () => emit(
            state.copyWith(verifyingPhoneState: VerifyingStates.verifying),
          ),
        );

    if (availabilityResult.isLeft()) {
      final Failure failure = availabilityResult.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      emit(state.copyWith(verifyingPhoneState: VerifyingStates.notVerified));
      return;
    }

    if (availabilityResult.getOrElse(() => throw Exception())) {
      emit(VerifyPhoneState(previousState: state));
      return;
    }

    emit(state.copyWith(verifyingPhoneState: VerifyingStates.notVerified));
  }

  void submitWithUnverifiedPhone() {
    verifyPhoneButtonShake = true;
    emit(state.copyWith(verifyPhoneButtonSuccessColor: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      verifyPhoneButtonShake = false;
    });
  }

  void emailControllerListener() {
    setEmailButtonIfAnyPhoneChangeHappened();
  }

  void setEmailButtonIfAnyPhoneChangeHappened() {
    // if (!verifiedEmails.contains(brandEmailCubit.controller.text.trim())) {
    //   emit(state.copyWith(verifyingEmailState: VerifyingStates.notVerified));
    // } else {
    //   emit(state.copyWith(verifyingEmailState: VerifyingStates.verified));
    // }
  }

  Future<void> verifyEmail() async {
    // final EmailExistenceCheckResult checkResult = await brandEmailCubit
    //     .isEmailExists(
    //       startVerifying: () => emit(
    //         state.copyWith(verifyingEmailState: VerifyingStates.verifying),
    //       ),
    //       isEmailShouldBeExists: false,
    //     );
    // if (checkResult == EmailExistenceCheckResult.doesNotExist) {
    //   emit(VerifyEmailState(previousState: state));
    // } else {
    //   emit(state.copyWith(verifyingEmailState: VerifyingStates.notVerified));
    // }
  }

  void submitWithUnverifiedEmail() {
    verifyEmailButtonShake = true;
    emit(state.copyWith(verifyEmailButtonSuccessColor: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      verifyEmailButtonShake = false;
    });
  }

  void backFromVerifyingPhonePageWithoutVerifying({
    required VerifyingStates verifyingStates,
  }) => emit(state.copyWith(verifyingPhoneState: verifyingStates));

  void backFromVerifyingEmailPageWithoutVerifying({
    required VerifyingStates verifyingStates,
  }) => emit(state.copyWith(verifyingEmailState: verifyingStates));

  Future<void> submitBrand({required PartitionEntity partitionEntity}) async {
    if (state.submitting) return;

    bool isAllFieldsValid = true;

    if (state.mainImage == null) {
      onSubmitWithoutMainPhoto();
      isAllFieldsValid = false;
    }

    if (state.coverImage == null) {
      onSubmitWithoutCoverPhoto();
      isAllFieldsValid = false;
    }

    // TODO: check if brand name repeated
    if (true) {
      isAllFieldsValid = false;
    }

    if (state.verifyingEmailState == VerifyingStates.notVerified) {
      submitWithUnverifiedEmail();
      isAllFieldsValid = false;
    }

    if (state.verifyingPhoneState == VerifyingStates.notVerified) {
      submitWithUnverifiedPhone();
      isAllFieldsValid = false;
    }

    if (!passwordCubit.formKey.currentState!.validate()) {
      passwordCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }

    if (!confirmPasswordCubit.formKey.currentState!.validate()) {
      confirmPasswordCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }

    if (brandLocation == null) {
      submitWithUnselectedLocation();
      isAllFieldsValid = false;
    }

    if (state.deliveryTimeFrom == null) {
      submitWithUnselectedDeliveryTimeFrom();
      isAllFieldsValid = false;
    }

    if (state.deliveryTimeTo == null) {
      submitWithUnselectedDeliveryTimeTo();
      isAllFieldsValid = false;
    }

    if (!brandDeliveryFeeCubit.formKey.currentState!.validate()) {
      brandDeliveryFeeCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }

    if (state.deliveryZones.isEmpty) {
      submitWithUnselectedDeliveryZones();
      isAllFieldsValid = false;
    }

    if (!isAllFieldsValid) {
      return;
    }

    emit(state.copyWith(submitting: true));

    createBrandCancelToken?.cancel();
    createBrandCancelToken = CancelToken();

    final BrandEntity brandEntity = BrandEntity(
      brandId: null,
      brandName: brandNameCubit.controller.text.trim(),
      brandImage: '',
      brandCoverImage: '',
      brandDescription: brandDescriptionController.text.trim(),
      brandPhone: brandPhoneCubit.theCompletePhoneNumber,
      brandCountryKey: brandPhoneCubit.state.countryKey,
      brandCountryCode: brandPhoneCubit.state.countryCode,
      brandEmail: "brandEmailCubit.controller.text.trim()",
      brandLatLng: brandLocation!,
      brandWrittenLocation: state.userTextLocation!,
      brandDelivery: BrandDeliveryEntity(
        deliveryFee: double.parse(brandDeliveryFeeCubit.controller.text.trim()),
        deliveryTimeFrom: state.deliveryTimeFrom!,
        deliveryTimeTo: state.deliveryTimeTo!,
        deliveryZones: state.deliveryZones,
      ),
      isBrandVerified: false,
      brandOrdersRate: 0.0,
      brandRank: 0.0,
      isBrandOpen: false,
      brandPartition: partitionEntity,
    );

    // final Either<Failure, LoginOrSignUpResultEntity> submitBrandDataResult =
    //     await createBrandUseCase.call(
    //       brandEntity: brandEntity,
    //       password: passwordCubit.controller.text,
    //       mainImage: state.mainImage!,
    //       coverImage: state.coverImage!,
    //       cancelToken: createBrandCancelToken!,
    //     );
    //
    // createBrandCancelToken?.cancel();
    //
    // if (submitBrandDataResult.isLeft()) {
    //   final Failure failure = submitBrandDataResult.swap().getOrElse(
    //     () => throw Exception(),
    //   );
    //   showToast(text: failure.message, state: ToastStates.error);
    //   emit(state.copyWith(submitting: false));
    //   return;
    // }

    emit(SuccessCreation(previousState: state));
  }
}
