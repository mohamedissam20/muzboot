import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/admin/features/create_brand/domain/use_cases/create_brand_use_case.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/admin/features/set_delivery_zones/controller/set_delivery_zones_states.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'package:shopping/shared/text_form_fields/conditional_email/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/price/cubit/price_form_field_cubit.dart';
import '../../../../../shared/components/toast.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/admin/injection_container.dart' as admin_di;
import 'package:shopping/shared/text_form_fields/phone/cubit/phone_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/password/cubit/password_form_field_cubit.dart';

class CreateBrandCubit extends Cubit<CreateBrandStates> {
  final CreateBrandUseCase createBrandUseCase;

  CreateBrandCubit({required this.createBrandUseCase})
    : super(CreateBrandStates.initial());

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
  final ConditionalEmailFormFieldCubit brandEmailCubit = admin_di
      .sl<ConditionalEmailFormFieldCubit>();

  final PhoneFormFieldCubit brandPhoneCubit = admin_di
      .sl<PhoneFormFieldCubit>();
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

  void setDeliveryTimeFrom(int value) {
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

  void setDeliveryTimeTo(int value) {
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

    // TODO: check if brand email repeated
    if (true) {
      isAllFieldsValid = false;
    }

    // TODO: check if brand phone repeated
    if (true) {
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
      brandEmail: brandEmailCubit.controller.text.trim(),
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

    final Either<Failure, LoginOrSignUpResultEntity> submitBrandDataResult =
        await createBrandUseCase.call(
          brandEntity: brandEntity,
          password: passwordCubit.controller.text,
          mainImage: state.mainImage!,
          coverImage: state.coverImage!,
          cancelToken: createBrandCancelToken!,
        );

    createBrandCancelToken?.cancel();

    if (submitBrandDataResult.isLeft()) {
      final Failure failure = submitBrandDataResult.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      emit(state.copyWith(submitting: false));
      return;
    }

    emit(SuccessCreation(previousState: state));
  }
}
