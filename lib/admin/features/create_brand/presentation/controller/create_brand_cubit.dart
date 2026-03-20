import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/admin/features/create_brand/domain/use_cases/create_brand_use_case.dart';
import 'package:shopping/admin/features/create_brand/domain/use_cases/get_partition_brands_names_use_case.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'package:shopping/shared/toast/toast.dart';

import '../../../../../shared/Themes/color_manager.dart';
import '../../../../../shared/Themes/text_styles.dart';
import '../../../../../shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import '../../../../../admin/injection_container.dart' as admin_di;
import '../../../../../shared/text_form_fields/email/cubit/email_form_field_cubit.dart';
import '../../../../../shared/text_form_fields/phone/cubit/phone_form_field_cubit.dart';
import '../../domain/use_cases/get_partition_brands_emails_use_case.dart';
import '../../domain/use_cases/get_partition_brands_phones_use_case.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/admin/injection_container.dart' as admin_di;
import 'package:shopping/shared/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/phone/cubit/phone_form_field_cubit.dart';
import 'package:shopping/shared/themes/color_manager.dart';
import 'package:shopping/shared/themes/text_styles.dart';

class CreateBrandCubit extends Cubit<CreateBrandStates> {
  final CreateBrandUseCase createBrandUseCase;
  final GetPartitionBrandsNamesUseCase getPartitionBrandsNamesUseCase;
  final GetPartitionBrandsEmailsUseCase getPartitionBrandsEmailsUseCase;
  final GetPartitionBrandsPhonesUseCase getPartitionBrandsPhonesUseCase;

  CreateBrandCubit({required this.createBrandUseCase, required this.getPartitionBrandsNamesUseCase, required this.getPartitionBrandsEmailsUseCase, required this.getPartitionBrandsPhonesUseCase}) : super(CreateBrandStates.initial());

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
    return super.close();
  }

  @override
  void emit(CreateBrandStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  final ConditionalNameFormFieldCubit brandNameCubit = admin_di
      .sl<ConditionalNameFormFieldCubit>();
  final EmailFormFieldCubit brandEmailCubit = admin_di
      .sl<EmailFormFieldCubit>();
  final PhoneFormFieldCubit brandPhoneCubit = admin_di
      .sl<PhoneFormFieldCubit>();

  final TextEditingController brandDescriptionController =
  TextEditingController();

  LocationFormFieldCubit locationCubit = admin_di.sl<LocationFormFieldCubit>();

  bool locationShake = false;

  LatLng? brandLocation;

  final List<String> partitionBrandsNames = [];
  final List<String> partitionBrandsEmails = [];
  final List<String> partitionBrandsPhones = [];

  Future<void> start({required PartitionEntity partitionEntity}) async {
    emit(state.copyWith(startLoading: Loading()));

    Failure? anyFailure;

    await Future.wait([getPartitionBrandsNames(partitionId: partitionEntity.partitionId, setFailure: (f) => anyFailure ??= f), getPartitionBrandsEmails(partitionId: partitionEntity.partitionId, setFailure: (f) => anyFailure ??= f), getPartitionBrandsPhones(partitionId: partitionEntity.partitionId, setFailure: (f) => anyFailure ??= f)]);

    if (anyFailure != null) {
      return emit(state.copyWith(startLoading: FailureLoading(anyFailure!.message)));
    }

    emit(state.copyWith(startLoading: SuccessfulLoading()));
  }

  Future<void> getPartitionBrandsNames({required String partitionId, required void Function(Failure) setFailure}) async {
    getPartitionBrandsNamesCancelToken?.cancel();
    getPartitionBrandsNamesCancelToken = CancelToken();
    partitionBrandsNames.clear();
    final Either<Failure, List<String>> getPartitionBrandsNamesResult = await getPartitionBrandsNamesUseCase(partitionId: partitionId, cancelToken: getPartitionBrandsNamesCancelToken!);
    getPartitionBrandsNamesCancelToken?.cancel();
    if (getPartitionBrandsNamesResult.isLeft()) {
      final Failure failure = getPartitionBrandsNamesResult.swap().getOrElse(() => throw Exception());
      setFailure(failure);
    } else {
      final List<String> partitionBrandsNamesResult = getPartitionBrandsNamesResult.getOrElse(() => throw Exception());
      partitionBrandsNames.addAll(partitionBrandsNamesResult);
    }
  }

  Future<void> getPartitionBrandsEmails({required String partitionId, required void Function(Failure) setFailure}) async {
    getPartitionBrandsEmailsCancelToken?.cancel();
    getPartitionBrandsEmailsCancelToken = CancelToken();
    partitionBrandsEmails.clear();
    final Either<Failure, List<String>> getPartitionBrandsEmailsResult = await getPartitionBrandsEmailsUseCase(partitionId: partitionId, cancelToken: getPartitionBrandsEmailsCancelToken!);
    getPartitionBrandsEmailsCancelToken?.cancel();
    if (getPartitionBrandsEmailsResult.isLeft()) {
      final Failure failure = getPartitionBrandsEmailsResult.swap().getOrElse(() => throw Exception());
      setFailure(failure);
    } else {
      final List<String> partitionBrandsEmailsResult = getPartitionBrandsEmailsResult.getOrElse(() => throw Exception());
      partitionBrandsEmails.addAll(partitionBrandsEmailsResult);
    }
  }

  Future<void> getPartitionBrandsPhones({required String partitionId, required void Function(Failure) setFailure}) async {
    getPartitionBrandsPhonesCancelToken?.cancel();
    getPartitionBrandsPhonesCancelToken = CancelToken();
    partitionBrandsPhones.clear();
    final Either<Failure, List<String>> getPartitionBrandsPhonesResult = await getPartitionBrandsPhonesUseCase(partitionId: partitionId, cancelToken: getPartitionBrandsPhonesCancelToken!);
    getPartitionBrandsPhonesCancelToken?.cancel();
    if (getPartitionBrandsPhonesResult.isLeft()) {
      final Failure failure = getPartitionBrandsPhonesResult.swap().getOrElse(() => throw Exception());
      setFailure(failure);
    } else {
      final List<String> partitionBrandsPhonesResult = getPartitionBrandsPhonesResult.getOrElse(() => throw Exception());
      partitionBrandsPhones.addAll(partitionBrandsPhonesResult);
    }
  }

  Future<void> backDialog({
    required BuildContext context,
    required BuildContext navigationContext,
  }) async {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext dialogBuilderContext) =>
          AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            backgroundColor: ColorManager.themeSameColor(
              context: dialogBuilderContext,
            ),
            title: Text(
              'WARNING',
              style: TextStyles.font24Bold(context: dialogBuilderContext),
            ),
            content: Text(
              "Are you sure that you want to cancel this form ?",
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.font20Regular(context: dialogBuilderContext),
            ),
            actions: [
              GestureDetector(
                onTap: () {
                  Navigator.pop(dialogBuilderContext); // Close the dialog
                },
                child: Text(
                  'cancel',
                  style: TextStyles.font20Bold(
                    context: dialogBuilderContext,
                  ).copyWith(color: Colors.green),
                ),
              ),
              SizedBox(width: 5),
              GestureDetector(
                onTap: () {
                  Navigator.pop(dialogBuilderContext);
                  navigationContext.pop();
                },
                child: Text(
                  'yes',
                  style: TextStyles.font20Bold(
                    context: dialogBuilderContext,
                  ).copyWith(color: Colors.green),
                ),
              ),
            ],
          ),
    );
  }

  void selectLocation({
    required LatLng selectedLocation,
    required String selectedTextLocation,
  }) {
    brandLocation = selectedLocation;
    emit(
      state.copyWith(
        isVerifiedLocation: true,
        userTextLocation: selectedTextLocation,
      ),
    );
  }
  void submitWithUnselectedLocation() {
    if (!state.isPreferToWriteState) {
      locationShake = true;
      emit(state.copyWith(isVerifiedLocation: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        locationShake = false;
      });
    } else {
      locationCubit.onSubmitInvalidForm();
    }
  }
  void cancelSelectedLocation() {
    brandLocation = null;
    emit(state.copyWith(userTextLocation: null));
  }


  Future<void> submitBrand({required String partitionId,required BrandEntity brandEntity,required String password}) async {
    emit(state.copyWith(submitting: true));
    createBrandCancelToken?.cancel();
    createBrandCancelToken = CancelToken();
    final Either<Failure, LoginOrSignUpResultEntity> submitBrandDataResult = await createBrandUseCase.call(
      brandEntity: brandEntity,
      password: password,
      mainImage: state.mainImage!,
      coverImage: state.coverImage!,
      cancelToken: createBrandCancelToken!,
    );
    createBrandCancelToken?.cancel();
    if (submitBrandDataResult.isLeft()) {
      final Failure failure = submitBrandDataResult.swap().getOrElse(() => throw Exception());
      showToast(text: failure.message, state: ToastStates.error);
      return emit(state.copyWith(submitting: false));
    }
    else {
      emit(SuccessCreation(previousState: state));
    }
  }

  void togglePreferToRight() {
    if (brandLocation != null) brandLocation = null;
    emit(
      state.copyWith(
        isPreferToWriteState: !state.isPreferToWriteState,
        userTextLocation: null,
        isVerifiedLocation: true,
      ),
    );
    locationCubit.correctFormFieldColor();
  }
}
