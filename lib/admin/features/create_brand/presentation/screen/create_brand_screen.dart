import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/admin/core/routes.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_cubit.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/shared/components/after_loading_custom_widget.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/components/if_text_big_then_slide.dart';
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/shared/features/google_maps/presentation/map/screen/map_screen.dart';
import 'package:shopping/shared/functions/dialog.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/shared/text_form_fields/conditional_email/conditional_email_form_field.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/conditional_name_form_field.dart';
import 'package:shopping/shared/text_form_fields/notes_or_description_text_field.dart';
import 'package:shopping/shared/text_form_fields/phone/phone_form_field.dart';
import 'package:shopping/shared/text_form_fields/price/price_form_field.dart';
import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:shopping/shared/utils/text_styles.dart';

import '../../../../../shared/components/loading_dialog.dart';
import '../../../../../shared/utils/color_manager.dart';
import '../../../../../shared/text_form_fields/shared_field_components.dart';
import '../../../../../shared/functions/pick_image.dart';
import '../../../set_delivery_zones/controller/set_delivery_zones_states.dart';

class CreateBrandScreen extends StatelessWidget {
  final PartitionEntity partitionEntity;
  const CreateBrandScreen({super.key, required this.partitionEntity});

  @override
  Widget build(BuildContext navigateContext) {
    CreateBrandCubit cubit = navigateContext.read<CreateBrandCubit>();

    return BlocSelector<CreateBrandCubit, CreateBrandStates, bool>(
      selector: (CreateBrandStates state) => state.startLoading is Loading,
      builder: (BuildContext scffoldContext, bool startLoading) => WillPopScope(
        onWillPop: startLoading
            ? () async => false
            : () async {
                await showAppDialog(
                  context: scffoldContext,
                  title: "Exit",
                  content: "Are you sure you want to exit?",
                  cancelText: "Cancel",
                  confirmText: "Yes",
                  onConfirm: () {
                    Navigator.pop(navigateContext);
                  },
                );
                return false;
              },
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            toolbarHeight: 56.h,
            leading: IconButton(
              onPressed: startLoading
                  ? null
                  : () async {
                      await showAppDialog(
                        context: scffoldContext,
                        title: "Exit",
                        content: "Are you sure you want to exit?",
                        cancelText: "Cancel",
                        confirmText: "Yes",
                        onConfirm: () {
                          Navigator.pop(navigateContext);
                        },
                      );
                    },
              padding: EdgeInsetsDirectional.zero,
              icon: Icon(
                Icons.arrow_back_ios,
                size: 24.r,
                color: startLoading
                    ? ColorManager.grey(context: scffoldContext)
                    : ColorManager.themeReverseColor(context: scffoldContext),
              ),
            ),
            title: Text("create brand"),
            centerTitle: true,
          ),
          body: BlocListener<CreateBrandCubit, CreateBrandStates>(
            listener: (context, state) {
              if (state is SuccessCreation) {
                showAppDialog(
                  context: context,
                  title: "Success",
                  content: "Brand has been created successfully!",
                  type: DialogType.success,
                  confirmText: "Great",
                  onConfirm: () {
                    Navigator.pop(navigateContext);
                  },
                );
              }
            },
            listenWhen: (previous, current) => current is SuccessCreation,
            child: AfterLoadingCustomWidget<CreateBrandCubit, CreateBrandStates>(
              selector: (CreateBrandStates state) => state.startLoading,
              refreshFunction: () async {
                cubit.start(partitionEntity: partitionEntity);
              },
              builder: (_) => Stack(
                children: [
                  SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Container(
                      color: ColorManager.grey(
                        context: scffoldContext,
                      ).withOpacity(0.06),
                      child: Column(
                        children: [
                          // Top Image Picker Section (Cover & Logo)
                          SizedBox(
                            height: 240.h,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Cover Image Area
                                BlocSelector<
                                  CreateBrandCubit,
                                  CreateBrandStates,
                                  File?
                                >(
                                  selector: (state) => state.coverImage,
                                  builder: (context, coverImage) {
                                    return Align(
                                      alignment: Alignment.topCenter,
                                      child: GestureDetector(
                                        onTap: () {
                                          showImagePickerOptions(
                                            context1: scffoldContext,
                                            isCover: true,
                                            showDeleteOption:
                                                cubit.state.coverImage != null,
                                            onDelete: () =>
                                                cubit.setCoverImage(file: null),
                                            onGetImage: (file) {
                                              cubit.setCoverImage(file: file);
                                            },
                                          );
                                        },
                                        child: BlocSelector<CreateBrandCubit, CreateBrandStates, bool>(
                                          selector: (CreateBrandStates state) =>
                                              state.coverImageSuccessColor,
                                          builder: (_, bool coverImageSuccessColor) {
                                            return ShakeWidget(
                                              shake: coverImageSuccessColor,
                                              child: Container(
                                                width: double.infinity,
                                                height: 203.h,
                                                decoration: BoxDecoration(
                                                  color:
                                                      ColorManager.appMainColor(
                                                        context: scffoldContext,
                                                      ).withOpacity(0.05),
                                                ),
                                                child: Stack(
                                                  alignment: Alignment.center,
                                                  children: [
                                                    if (coverImage != null)
                                                      Positioned.fill(
                                                        child: Image.file(
                                                          coverImage,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                    if (coverImage == null)
                                                      Icon(
                                                        Icons
                                                            .wallpaper_outlined,
                                                        size: 50.r,
                                                        color:
                                                            ColorManager.appMainColor(
                                                              context:
                                                                  scffoldContext,
                                                            ).withOpacity(0.2),
                                                      ),
                                                    Positioned(
                                                      top: 10.h,
                                                      right: 10.w,
                                                      child: CircleAvatar(
                                                        radius: 18.r,
                                                        backgroundColor:
                                                            Colors.white,
                                                        child: Icon(
                                                          coverImage != null
                                                              ? Icons.edit
                                                              : Icons.add,
                                                          size: 18.r,
                                                          color: ColorManager.appMainColor(
                                                            context:
                                                                scffoldContext,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                // Profile Logo Area
                                Positioned(
                                  bottom: 10.h,
                                  child: BlocSelector<CreateBrandCubit, CreateBrandStates, File?>(
                                    selector: (CreateBrandStates state) =>
                                        state.mainImage,
                                    builder:
                                        (
                                          BuildContext mainImageContext,
                                          File? mainImage,
                                        ) {
                                          return GestureDetector(
                                            onTap: () {
                                              showImagePickerOptions(
                                                context1: scffoldContext,
                                                showDeleteOption:
                                                    mainImage != null,
                                                onDelete: () => cubit
                                                    .setMainImage(file: null),
                                                onGetImage: (file) {
                                                  cubit.setMainImage(
                                                    file: file,
                                                  );
                                                },
                                              );
                                            },
                                            child:
                                                BlocSelector<
                                                  CreateBrandCubit,
                                                  CreateBrandStates,
                                                  bool
                                                >(
                                                  selector:
                                                      (
                                                        CreateBrandStates state,
                                                      ) => state
                                                          .mainImageSuccessColor,
                                                  builder: (_, bool mainImageSuccessColor) {
                                                    return Stack(
                                                      children: [
                                                        Container(
                                                          width: 100.r,
                                                          height: 100.r,
                                                          decoration: BoxDecoration(
                                                            color: Colors.white,
                                                            shape:
                                                                BoxShape.circle,
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color: Colors
                                                                    .black
                                                                    .withOpacity(
                                                                      0.1,
                                                                    ),
                                                                blurRadius: 10,
                                                                offset:
                                                                    const Offset(
                                                                      0,
                                                                      5,
                                                                    ),
                                                              ),
                                                            ],
                                                            border: Border.all(
                                                              color:
                                                                  Colors.white,
                                                              width: 3,
                                                            ),
                                                          ),
                                                          child: ClipOval(
                                                            child:
                                                                mainImage !=
                                                                    null
                                                                ? Image.file(
                                                                    mainImage,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  )
                                                                : Icon(
                                                                    Icons
                                                                        .image_outlined,
                                                                    size: 40.r,
                                                                    color: ColorManager.appMainColor(
                                                                      context:
                                                                          scffoldContext,
                                                                    ).withOpacity(0.4),
                                                                  ),
                                                          ),
                                                        ),
                                                        Positioned(
                                                          bottom: 0,
                                                          right: 0,
                                                          child: Container(
                                                            width: 28.r,
                                                            height: 28.r,
                                                            decoration: BoxDecoration(
                                                              color: ColorManager.appMainColor(
                                                                context:
                                                                    scffoldContext,
                                                              ),
                                                              shape: BoxShape
                                                                  .circle,
                                                              border: Border.all(
                                                                color: Colors
                                                                    .white,
                                                                width: 2,
                                                              ),
                                                            ),
                                                            child: Icon(
                                                              mainImage != null
                                                                  ? Icons.edit
                                                                  : Icons.add,
                                                              size: 18.r,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    );
                                                  },
                                                ),
                                          );
                                        },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            "Brand Identity",
                            style: TextStyles.font18Bold(
                              context: scffoldContext,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            "Upload your logo and cover to define your presence",
                            style:
                                TextStyles.font12Regular(
                                  context: scffoldContext,
                                ).copyWith(
                                  color: ColorManager.grey(
                                    context: scffoldContext,
                                  ),
                                ),
                          ),
                          SizedBox(height: 24.h),

                          // Brand Identity Section Card
                          SectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomFieldLabel(label: "BRAND NAME"),
                                ConditionalNameFormField(
                                  cubit: cubit.brandNameCubit,
                                  hintText: "e.g. Atelier Digital",
                                  isEnabled: !startLoading,
                                ),
                                SizedBox(height: 16.h),
                                const CustomFieldLabel(label: "BRAND EMAIL"),
                                ConditionalEmailFormField(
                                  cubit: cubit.brandEmailCubit,
                                  hintText: "contact@brand.com",
                                  isEnabled: !startLoading,
                                ),
                                SizedBox(height: 16.h),
                                const CustomFieldLabel(label: "BRAND PHONE"),
                                PhoneFormField(
                                  cubit: cubit.brandPhoneCubit,
                                  hintText: "000-000-0000",
                                  isEnabled: !startLoading,
                                  fullFormContextForFocusNodes: scffoldContext,
                                ),
                                SizedBox(height: 16.h),
                                const CustomFieldLabel(
                                  label: "BRAND DESCRIPTION",
                                ),
                                NotesOrDescriptionTextField(
                                  controller: cubit.brandDescriptionController,
                                  enable: !startLoading,
                                  label: 'Describe the soul of your brand...',
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),

                          // Physical Location Section Card
                          SectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Physical Location",
                                          style: TextStyles.font15Bold(
                                            context: scffoldContext,
                                          ),
                                        ),
                                        Text(
                                          "Where your brand lives",
                                          style:
                                              TextStyles.font12Regular(
                                                context: scffoldContext,
                                              ).copyWith(
                                                color: ColorManager.grey(
                                                  context: scffoldContext,
                                                ),
                                              ),
                                        ),
                                      ],
                                    ),
                                    Icon(
                                      Icons.location_on,
                                      color: ColorManager.appMainColor(
                                        context: scffoldContext,
                                      ),
                                      size: 24.r,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16.r),
                                  child: BlocSelector<CreateBrandCubit, CreateBrandStates, String?>(
                                    selector: (state) => state.userTextLocation,
                                    builder: (context, userTextLocation) {
                                      final bool hasLocation =
                                          cubit.brandLocation != null;

                                      return Container(
                                        width: double.infinity,
                                        height: 120.h,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              ColorManager.appMainColor(
                                                context: scffoldContext,
                                              ).withOpacity(
                                                hasLocation ? 0.08 : 0.03,
                                              ),
                                              ColorManager.appMainColor(
                                                context: scffoldContext,
                                              ).withOpacity(
                                                hasLocation ? 0.12 : 0.05,
                                              ),
                                            ],
                                          ),
                                        ),
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            // Stylized Location Icon in background
                                            Positioned(
                                              right: -10.w,
                                              bottom: -10.h,
                                              child: Icon(
                                                Icons.location_on_rounded,
                                                size: 100.r,
                                                color:
                                                    ColorManager.appMainColor(
                                                      context: scffoldContext,
                                                    ).withOpacity(0.09),
                                              ),
                                            ),

                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 20.w,
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      // Left Side: Icon & Info
                                                      Container(
                                                        padding: EdgeInsets.all(
                                                          12.r,
                                                        ),
                                                        decoration: BoxDecoration(
                                                          color: Colors.white,
                                                          shape:
                                                              BoxShape.circle,
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Colors
                                                                  .black
                                                                  .withOpacity(
                                                                    0.05,
                                                                  ),
                                                              blurRadius: 10,
                                                              offset:
                                                                  const Offset(
                                                                    0,
                                                                    4,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Icon(
                                                          hasLocation
                                                              ? Icons
                                                                    .location_on_rounded
                                                              : Icons
                                                                    .add_location_alt_rounded,
                                                          color: ColorManager.appMainColor(
                                                            context:
                                                                scffoldContext,
                                                          ),
                                                          size: 24.r,
                                                        ),
                                                      ),
                                                      SizedBox(width: 16.w),
                                                      Expanded(
                                                        child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              "Pick Location",
                                                              style: TextStyles.font14Bold(
                                                                context:
                                                                    scffoldContext,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              height: 2.h,
                                                            ),
                                                            Text(
                                                              hasLocation
                                                                  ? "success set"
                                                                  : "Tap to set the physical address",
                                                              maxLines: 2,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style:
                                                                  TextStyles.font12Regular(
                                                                    context:
                                                                        scffoldContext,
                                                                  ).copyWith(
                                                                    color: ColorManager.grey(
                                                                      context:
                                                                          scffoldContext,
                                                                    ),
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),

                                                      // Action Button
                                                      SizedBox(
                                                        width: hasLocation
                                                            ? 100.w
                                                            : 80.w,
                                                        child: SharedButton(
                                                          text: hasLocation
                                                              ? "Change"
                                                              : "Set",
                                                          func: startLoading
                                                              ? null
                                                              : () async {
                                                                  final resilt = await navigateContext.push(
                                                                    Routes
                                                                        .mapScreen,
                                                                    extra: GoogleMapScreenModel(
                                                                      initialLocation:
                                                                          null,
                                                                      isCreateAccount:
                                                                          true,
                                                                    ),
                                                                  );
                                                                  if (resilt !=
                                                                          null &&
                                                                      resilt
                                                                          is SetModel) {
                                                                    final SetModel
                                                                    setModel =
                                                                        resilt;
                                                                    cubit.brandLocation =
                                                                        setModel
                                                                            .userLocation;
                                                                    cubit.selectLocation(
                                                                      selectedLocation:
                                                                          setModel
                                                                              .userLocation,
                                                                      selectedTextLocation:
                                                                          setModel
                                                                              .userTextLocation,
                                                                    );
                                                                  }
                                                                },
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(height: 8.h),
                                                if (hasLocation)
                                                  IfTextBigThenSlide(
                                                    text: userTextLocation!,
                                                    textStyle:
                                                        TextStyles.font12Regular(
                                                          context:
                                                              scffoldContext,
                                                        ).copyWith(
                                                          color: ColorManager.grey(
                                                            context:
                                                                scffoldContext,
                                                          ),
                                                        ),
                                                    ifTextIsNotBig:
                                                        TextPositionIfNotSliding
                                                            .center,
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),

                          // Delivery Logistics Section Card
                          SectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.delivery_dining_outlined,
                                      color: ColorManager.grey(
                                        context: scffoldContext,
                                      ),
                                      size: 20.r,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      "Delivery Logistics",
                                      style: TextStyles.font15Bold(
                                        context: scffoldContext,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const CustomFieldLabel(label: "FROM"),
                                          BlocSelector<
                                            CreateBrandCubit,
                                            CreateBrandStates,
                                            int?
                                          >(
                                            selector: (state) =>
                                                state.deliveryTimeFrom,
                                            builder: (context, deliveryTimeFrom) {
                                              return TextFormField(
                                                readOnly: true,
                                                onTap: () => _showMinutePicker(
                                                  context: context,
                                                  onSelected: (val) => cubit
                                                      .setDeliveryTimeFrom(val),
                                                  title:
                                                      "Select START Duration",
                                                ),
                                                decoration:
                                                    SharedFieldComponents.decoration(
                                                      context: scffoldContext,
                                                      isValidField: true,
                                                      isEnabled: !startLoading,
                                                      hintText:
                                                          deliveryTimeFrom !=
                                                              null
                                                          ? "$deliveryTimeFrom mins"
                                                          : "--:--",
                                                      suffixIcon: Icon(
                                                        Icons.access_time,
                                                        size: 18.r,
                                                      ),
                                                    ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const CustomFieldLabel(label: "TO"),
                                          BlocSelector<
                                            CreateBrandCubit,
                                            CreateBrandStates,
                                            int?
                                          >(
                                            selector: (state) =>
                                                state.deliveryTimeTo,
                                            builder: (context, deliveryTimeTo) {
                                              return TextFormField(
                                                readOnly: true,
                                                onTap: () => _showMinutePicker(
                                                  context: context,
                                                  onSelected: (val) => cubit
                                                      .setDeliveryTimeTo(val),
                                                  title: "Select END Duration",
                                                  minValue: cubit
                                                      .state
                                                      .deliveryTimeFrom,
                                                ),
                                                decoration:
                                                    SharedFieldComponents.decoration(
                                                      context: scffoldContext,
                                                      isValidField: true,
                                                      isEnabled: !startLoading,
                                                      hintText:
                                                          deliveryTimeTo != null
                                                          ? "$deliveryTimeTo mins"
                                                          : "--:--",
                                                      suffixIcon: Icon(
                                                        Icons.access_time,
                                                        size: 18.r,
                                                      ),
                                                    ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),
                                const CustomFieldLabel(
                                  label: "STANDARD DELIVERY FEE",
                                ),
                                PriceFormField(
                                  cubit: cubit.brandDeliveryFeeCubit,
                                  isEnabled: !startLoading,
                                  hintText: "0.00",
                                ),
                                SizedBox(height: 16.h),
                                Container(
                                  padding: EdgeInsets.all(12.r),
                                  decoration: BoxDecoration(
                                    color: ColorManager.appMainColor(
                                      context: scffoldContext,
                                    ).withOpacity(0.04),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Column(
                                    // crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.map_outlined,
                                            color: cubit.state.userTextLocation == null ? ColorManager.grey(context: scffoldContext) : ColorManager.appMainColor(
                                              context: scffoldContext,
                                            ),
                                            size: 18.r,
                                          ),
                                          SizedBox(width: 8.w),
                                          Expanded(
                                            child: Text(
                                              "Delivery Zone",
                                              style: TextStyles.font14Regular(
                                                context: scffoldContext,
                                              ).copyWith(
                                                color: cubit.state.userTextLocation == null ? ColorManager.grey(context: scffoldContext) : ColorManager.appMainColor(context: scffoldContext),
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: cubit.state.userTextLocation == null ? null :() async {
                                              final result = await navigateContext.push(
                                                Routes.setDeliveryZonesScreen,
                                                extra: {
                                                  'initialLocation': cubit.brandLocation,
                                                  'deliveryZones': cubit.state.deliveryZones,
                                                },
                                              );

                                              if(result != null && result is List<DeliveryZone>) {
                                                cubit.setDeliveryZones(zones: result);
                                              }
                                            },
                                            child: BlocSelector<
                                              CreateBrandCubit,
                                              CreateBrandStates,
                                              bool
                                            >(
                                              selector: (state) =>
                                                  state.deliveryZones.isNotEmpty,
                                              builder: (context, hasZones) {
                                                return Text(
                                                  hasZones ? "Edit" : "Set Now",
                                                  style:
                                                      TextStyles.font14Bold(
                                                        context: scffoldContext,
                                                      ).copyWith(
                                                        color:
                                                        cubit.state.userTextLocation == null ? ColorManager.grey(context: scffoldContext) : ColorManager.appMainColor(
                                                              context: scffoldContext,
                                                            ),
                                                      ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      if(cubit.state.userTextLocation == null)
                                      Text(
                                        """ "select brand location first" """,
                                        style: TextStyles.font10Bold(context: scffoldContext).copyWith(
                                          color: ColorManager.grey(context: scffoldContext),
                                        ),
                                      ),
                                      BlocSelector<
                                        CreateBrandCubit,
                                        CreateBrandStates,
                                        List<DeliveryZone>
                                      >(
                                        selector: (state) => state.deliveryZones,
                                        builder: (context, deliveryZones) {
                                          if (deliveryZones.isEmpty) {
                                            return const SizedBox.shrink();
                                          }

                                          return Column(
                                            children: [
                                              SizedBox(height: 8.h),
                                              SizedBox(
                                                height: 50.h,
                                                child: ListView.separated(
                                                  scrollDirection: Axis.horizontal,
                                                  itemCount: deliveryZones.length,
                                                  separatorBuilder: (_, __) =>
                                                      SizedBox(width: 8.w),
                                                  itemBuilder: (_, index) {
                                                    final zone = deliveryZones[index];
                                                    return Container(
                                                      width: 90.w,
                                                      padding: EdgeInsets.symmetric(
                                                        horizontal: 10.w,
                                                        vertical: 8.h,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: zone.color
                                                            .withOpacity(0.08),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              10.r,
                                                            ),
                                                        border: Border.all(
                                                          color: zone.color
                                                              .withOpacity(0.35),
                                                        ),
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          Container(
                                                            width: 12.r,
                                                            height: 12.r,
                                                            decoration: BoxDecoration(
                                                              color: zone.color,
                                                              shape: BoxShape.circle,
                                                            ),
                                                          ),
                                                          SizedBox(width: 8.w),
                                                          Expanded(
                                                            child: Column(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .center,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Text(
                                                                  zone.name,
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: TextStyles
                                                                      .font12Bold(
                                                                    context:
                                                                        scffoldContext,
                                                                  ),
                                                                ),
                                                                Text(
                                                                  "${zone.points.length} nodes",
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: TextStyles
                                                                      .font10Regular(
                                                                    context:
                                                                        scffoldContext,
                                                                  ).copyWith(
                                                                    color:
                                                                        ColorManager
                                                                            .grey(
                                                                      context:
                                                                          scffoldContext,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 32.h),

                          // Bottom Action Button
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Container(
                              width: double.infinity,
                              height: 50.h,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    ColorManager.appMainColor(
                                      context: scffoldContext,
                                    ),
                                    ColorManager.appMainColor(
                                      context: scffoldContext,
                                    ).withOpacity(0.7),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: ColorManager.appMainColor(
                                      context: scffoldContext,
                                    ).withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: MaterialButton(
                                onPressed: () {},
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Text(
                                  "Create Brand",
                                  style: TextStyles.font16Bold(
                                    context: scffoldContext,
                                  ).copyWith(color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 40.h),
                        ],
                      ),
                    ),
                  ),
                  // Loading Overlay
                  BlocSelector<CreateBrandCubit, CreateBrandStates, bool>(
                    selector: (CreateBrandStates state) => state.submitting,
                    builder: (_, bool submitting) {
                      if (!submitting) return const SizedBox.shrink();
                      return Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: Colors.black45,
                        child: const LoadingDialog(
                          title: "Please wait...",
                          message: "Submitting brand",
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showMinutePicker({
    required BuildContext context,
    required void Function(int) onSelected,
    required String title,
    int? minValue,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: TextStyles.font16Bold(context: context)),
              SizedBox(height: 16.h),
              SizedBox(
                height: 250.h,
                child: GridView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 2.2,
                    crossAxisSpacing: 10.w,
                    mainAxisSpacing: 10.h,
                  ),
                  itemCount: 24, // Up to 120 minutes (5 min increments)
                  itemBuilder: (context, index) {
                    final int minutes = (index + 1) * 5;
                    final bool isEnabled =
                        minValue == null || minutes > minValue;

                    return InkWell(
                      onTap: isEnabled
                          ? () {
                              onSelected(minutes);
                              Navigator.pop(context);
                            }
                          : null,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isEnabled
                              ? ColorManager.appMainColor(
                                  context: context,
                                ).withOpacity(0.05)
                              : Colors.grey.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: isEnabled
                                ? ColorManager.appMainColor(
                                    context: context,
                                  ).withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                          ),
                        ),
                        child: Text(
                          "$minutes m",
                          style: TextStyles.font14Bold(context: context)
                              .copyWith(
                                color: isEnabled
                                    ? ColorManager.appMainColor(
                                        context: context,
                                      )
                                    : Colors.grey,
                              ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SectionCard extends StatelessWidget {
  final Widget child;
  const SectionCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class CustomFieldLabel extends StatelessWidget {
  final String label;
  const CustomFieldLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h, left: 4.w),
      child: Text(
        label,
        style: TextStyles.font11Bold(context: context).copyWith(
          color: ColorManager.appMainColor(context: context).withOpacity(0.7),
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class LocationModel extends Equatable {
  final String? userTextLocation;
  final bool isVerifiedLocation;

  const LocationModel({
    required this.userTextLocation,
    required this.isVerifiedLocation,
  });

  @override
  List<Object?> get props => [userTextLocation, isVerifiedLocation];
}
