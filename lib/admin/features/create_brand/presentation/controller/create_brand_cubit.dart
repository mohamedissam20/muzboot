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
  CreateBrandCubit() : super(CreateBrandStates.initial());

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

  Future<void> start({required PartitionEntity partitionEntity}) async {
    emit(state.copyWith(startLoading: Loading()));
    await Future.delayed(const Duration(seconds: 3));
    emit(state.copyWith(startLoading: SuccessfulLoading()));
  }

  Future<void> backDialog({
    required BuildContext context,
    required BuildContext navigationContext,
  }) async {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext dialogBuilderContext) => AlertDialog(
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

  void cancelSelectedLocation() {
    brandLocation = null;
    emit(state.copyWith(userTextLocation: null));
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
