import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/admin/features/create_brand/domain/use_cases/create_brand_use_case.dart';
import 'package:shopping/admin/features/create_brand/domain/use_cases/get_partition_brands_names_use_case.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/admin/features/set_delivery_zones/controller/set_delivery_zones_states.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'package:shopping/shared/text_form_fields/conditional_email/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/price/cubit/price_form_field_cubit.dart';
import '../../../../../shared/components/toast.dart';
import '../../domain/use_cases/get_partition_brands_emails_use_case.dart';
import '../../domain/use_cases/get_partition_brands_phones_use_case.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/admin/injection_container.dart' as admin_di;
import 'package:shopping/shared/text_form_fields/phone/cubit/phone_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/password/cubit/password_form_field_cubit.dart';

class CreateBrandCubit extends Cubit<CreateBrandStates> {
  final CreateBrandUseCase createBrandUseCase;
  final GetPartitionBrandsNamesUseCase getPartitionBrandsNamesUseCase;
  final GetPartitionBrandsEmailsUseCase getPartitionBrandsEmailsUseCase;
  final GetPartitionBrandsPhonesUseCase getPartitionBrandsPhonesUseCase;

  CreateBrandCubit({
    required this.createBrandUseCase,
    required this.getPartitionBrandsNamesUseCase,
    required this.getPartitionBrandsEmailsUseCase,
    required this.getPartitionBrandsPhonesUseCase,
  }) : super(CreateBrandStates.initial());

  CancelToken? createBrandCancelToken;
  CancelToken? getPartitionBrandsNamesCancelToken;
  CancelToken? getPartitionBrandsEmailsCancelToken;
  CancelToken? getPartitionBrandsPhonesCancelToken;

  @override
  Future<void> close() {
    createBrandCancelToken?.cancel();
    getPartitionBrandsNamesCancelToken?.cancel();
    getPartitionBrandsEmailsCancelToken?.cancel();
    getPartitionBrandsPhonesCancelToken?.cancel();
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

  final List<String> partitionBrandsNames = [];
  final List<String> partitionBrandsEmails = [];
  final List<String> partitionBrandsPhones = [];

  Future<void> start({required PartitionEntity partitionEntity}) async {
    emit(state.copyWith(startLoading: Loading()));

    // Failure? anyFailure;
    //
    // await Future.wait([getPartitionBrandsNames(partitionId: partitionEntity.partitionId, setFailure: (f) => anyFailure ??= f), getPartitionBrandsEmails(partitionId: partitionEntity.partitionId, setFailure: (f) => anyFailure ??= f), getPartitionBrandsPhones(partitionId: partitionEntity.partitionId, setFailure: (f) => anyFailure ??= f)]);
    //
    // if (anyFailure != null) {
    //   return emit(state.copyWith(startLoading: FailureLoading(anyFailure!.message)));
    // }

    await Future.delayed(const Duration(seconds: 3));

    emit(state.copyWith(startLoading: SuccessfulLoading()));
  }

  Future<void> getPartitionBrandsNames({
    required String partitionId,
    required void Function(Failure) setFailure,
  }) async {
    getPartitionBrandsNamesCancelToken?.cancel();
    getPartitionBrandsNamesCancelToken = CancelToken();
    partitionBrandsNames.clear();
    final Either<Failure, List<String>> getPartitionBrandsNamesResult =
        await getPartitionBrandsNamesUseCase(
          partitionId: partitionId,
          cancelToken: getPartitionBrandsNamesCancelToken!,
        );
    getPartitionBrandsNamesCancelToken?.cancel();
    if (getPartitionBrandsNamesResult.isLeft()) {
      final Failure failure = getPartitionBrandsNamesResult.swap().getOrElse(
        () => throw Exception(),
      );
      setFailure(failure);
    } else {
      final List<String> partitionBrandsNamesResult =
          getPartitionBrandsNamesResult.getOrElse(() => throw Exception());
      partitionBrandsNames.addAll(partitionBrandsNamesResult);
    }
  }

  Future<void> getPartitionBrandsEmails({
    required String partitionId,
    required void Function(Failure) setFailure,
  }) async {
    getPartitionBrandsEmailsCancelToken?.cancel();
    getPartitionBrandsEmailsCancelToken = CancelToken();
    partitionBrandsEmails.clear();
    final Either<Failure, List<String>> getPartitionBrandsEmailsResult =
        await getPartitionBrandsEmailsUseCase(
          partitionId: partitionId,
          cancelToken: getPartitionBrandsEmailsCancelToken!,
        );
    getPartitionBrandsEmailsCancelToken?.cancel();
    if (getPartitionBrandsEmailsResult.isLeft()) {
      final Failure failure = getPartitionBrandsEmailsResult.swap().getOrElse(
        () => throw Exception(),
      );
      setFailure(failure);
    } else {
      final List<String> partitionBrandsEmailsResult =
          getPartitionBrandsEmailsResult.getOrElse(() => throw Exception());
      partitionBrandsEmails.addAll(partitionBrandsEmailsResult);
    }
  }

  Future<void> getPartitionBrandsPhones({
    required String partitionId,
    required void Function(Failure) setFailure,
  }) async {
    getPartitionBrandsPhonesCancelToken?.cancel();
    getPartitionBrandsPhonesCancelToken = CancelToken();
    partitionBrandsPhones.clear();
    final Either<Failure, List<String>> getPartitionBrandsPhonesResult =
        await getPartitionBrandsPhonesUseCase(
          partitionId: partitionId,
          cancelToken: getPartitionBrandsPhonesCancelToken!,
        );
    getPartitionBrandsPhonesCancelToken?.cancel();
    if (getPartitionBrandsPhonesResult.isLeft()) {
      final Failure failure = getPartitionBrandsPhonesResult.swap().getOrElse(
        () => throw Exception(),
      );
      setFailure(failure);
    } else {
      final List<String> partitionBrandsPhonesResult =
          getPartitionBrandsPhonesResult.getOrElse(() => throw Exception());
      partitionBrandsPhones.addAll(partitionBrandsPhonesResult);
    }
  }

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
    emit(state.copyWith(mainImage: file, mainImageSuccessColor: file != null ? true : false));
  }

  void setCoverImage({File? file}) {
    emit(state.copyWith(coverImage: file, coverImageSuccessColor: file != null ? true : false));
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

  bool checkIfConditionalNameFormFieldRepeated({
    required ConditionalNameFormFieldCubit conditionalNameFormFieldCubit,
    required bool repeatCondition,
  }) {
    if (conditionalNameFormFieldCubit.formKey.currentState != null) {
      if (conditionalNameFormFieldCubit.formKey.currentState!.validate()) {
        if (repeatCondition) {
          conditionalNameFormFieldCubit.isExistsName = true;
          if (!conditionalNameFormFieldCubit.formKey.currentState!.validate()) {
            conditionalNameFormFieldCubit.onSubmitInvalidForm();
          }
          return true;
        } else {
          return false;
        }
      } else {
        conditionalNameFormFieldCubit.onSubmitInvalidForm();
        return true;
      }
    } else {
      showToast(text: "something went error", state: ToastStates.error);
      return true;
    }
  }

  bool checkIfBrandNameRepeated() {
    return checkIfConditionalNameFormFieldRepeated(
      conditionalNameFormFieldCubit: brandNameCubit,
      repeatCondition: partitionBrandsNames.any(
        (brandProductName) =>
            brandProductName.trim().toLowerCase() ==
            brandNameCubit.controller.text.trim().toLowerCase(),
      ),
    );
  }

  bool checkIfConditionalEmailFormFieldRepeated({
    required ConditionalEmailFormFieldCubit conditionalEmailFormFieldCubit,
    required bool repeatCondition,
  }) {
    if (conditionalEmailFormFieldCubit.formKey.currentState != null) {
      if (conditionalEmailFormFieldCubit.formKey.currentState!.validate()) {
        if (repeatCondition) {
          conditionalEmailFormFieldCubit.isExistsEmail = true;
          if (!conditionalEmailFormFieldCubit.formKey.currentState!
              .validate()) {
            conditionalEmailFormFieldCubit.onSubmitInvalidForm();
          }
          return true;
        } else {
          return false;
        }
      } else {
        conditionalEmailFormFieldCubit.onSubmitInvalidForm();
        return true;
      }
    } else {
      showToast(text: "something went error", state: ToastStates.error);
      return true;
    }
  }

  bool checkIfBrandEmailRepeated() {
    print(partitionBrandsEmails);
    print(brandEmailCubit.controller.text.trim().toLowerCase());
    return checkIfConditionalEmailFormFieldRepeated(
      conditionalEmailFormFieldCubit: brandEmailCubit,
      repeatCondition: partitionBrandsEmails.any(
        (brandProductEmail) =>
            brandProductEmail.trim().toLowerCase() ==
            brandEmailCubit.controller.text.trim().toLowerCase(),
      ),
    );
  }

  bool checkIfPhoneFormFieldRepeated({
    required PhoneFormFieldCubit phoneFormFieldCubit,
    required bool repeatCondition,
  }) {
    if (phoneFormFieldCubit.formKey.currentState != null) {
      if (phoneFormFieldCubit.formKey.currentState!.validate()) {
        if (repeatCondition) {
          phoneFormFieldCubit.isExistsPhone = true;
          if (!phoneFormFieldCubit.formKey.currentState!.validate()) {
            phoneFormFieldCubit.onSubmitInvalidForm();
          }
          return true;
        } else {
          return false;
        }
      } else {
        phoneFormFieldCubit.onSubmitInvalidForm();
        return true;
      }
    } else {
      showToast(text: "something went error", state: ToastStates.error);
      return true;
    }
  }

  bool checkIfBrandPhoneRepeated() {
    return checkIfPhoneFormFieldRepeated(
      phoneFormFieldCubit: brandPhoneCubit,
      repeatCondition: partitionBrandsPhones.any(
        (brandProductPhone) =>
            brandProductPhone.trim() == brandPhoneCubit.controller.text.trim(),
      ),
    );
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
      state.copyWith(
        deliveryTimeTo: value,
        deliveryTimeToSuccessColor: true,
      ),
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

  Future<void> submitBrand({
    required PartitionEntity partitionEntity,
  }) async {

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

    if (checkIfBrandNameRepeated()) {
      isAllFieldsValid = false;
    }

    if (checkIfBrandEmailRepeated()) {
      isAllFieldsValid = false;
    }

    if (checkIfBrandPhoneRepeated()) {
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

    if(state.deliveryTimeFrom == null) {
      submitWithUnselectedDeliveryTimeFrom();
      isAllFieldsValid = false;
    }

    if(state.deliveryTimeTo == null) {
      submitWithUnselectedDeliveryTimeTo();
      isAllFieldsValid = false;
    }

    if (!brandDeliveryFeeCubit.formKey.currentState!.validate()) {
      brandDeliveryFeeCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }

    if(state.deliveryZones.isEmpty) {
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
