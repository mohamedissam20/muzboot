import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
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
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/conditional_name_form_field.dart';
import 'package:shopping/shared/text_form_fields/email/email_form_field.dart';
import 'package:shopping/shared/text_form_fields/notes_or_description_text_field.dart';
import 'package:shopping/shared/text_form_fields/phone/phone_form_field.dart';
import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:shopping/shared/utils/text_styles.dart';
import 'package:shopping/shared/features/google_maps/presentation/map/screen/map_screen.dart';

import '../../../../../shared/components/loading_dialog.dart';
import '../../../../../shared/utils/color_manager.dart';

class CreateBrandScreen extends StatelessWidget {
  final PartitionEntity partitionEntity;
  const CreateBrandScreen({super.key, required this.partitionEntity});

  @override
  Widget build(BuildContext navigateContext) {
    CreateBrandCubit cubit = navigateContext.read<CreateBrandCubit>();

    return BlocSelector<CreateBrandCubit, CreateBrandStates, bool>(
      selector: (CreateBrandStates state) => state.startLoading is Loading,
      builder: (BuildContext willPopContext, bool startLoading) => WillPopScope(
        onWillPop: startLoading
            ? () async => false
            : () async {
                await cubit.backDialog(
                  context: willPopContext,
                  navigationContext: navigateContext,
                );
                return false;
              },
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 56.h,
            leading: IconButton(
              onPressed: startLoading
                  ? null
                  : () async {
                      await cubit.backDialog(
                        context: willPopContext,
                        navigationContext: navigateContext,
                      );
                    },
              padding: EdgeInsetsDirectional.zero,
              icon: Icon(
                Icons.arrow_back_ios,
                size: 24.r,
                color: startLoading
                    ? ColorManager.grey(context: willPopContext)
                    : ColorManager.themeReverseColor(context: willPopContext),
              ),
            ),
            title: Text("create brand"),
            centerTitle: true,
          ),
          body: AfterLoadingCustomWidget<CreateBrandCubit, CreateBrandStates>(
            selector: (CreateBrandStates state) => state.startLoading,
            refreshFunction: () async {
              cubit.start(partitionEntity: partitionEntity);
            },
            builder: (_) => Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomLeft,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 153.6.w + 50.r,
                            child: Column(
                              children: [
                                Container(
                                  height: 153.6.w,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: ColorManager.appMainColorReverse(
                                      context: willPopContext,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: 50.r,
                                    color: ColorManager.appMainColor(
                                      context: willPopContext,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(10.r),
                            child: CircleAvatar(
                              radius: 55.r,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 50.r,
                                backgroundColor:
                                    ColorManager.appMainColorReverse(
                                      context: willPopContext,
                                    ),
                                child: Icon(
                                  Icons.add,
                                  size: 50.r,
                                  color: ColorManager.appMainColor(
                                    context: willPopContext,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ConditionalNameFormField(
                          cubit: cubit.brandNameCubit,
                          fieldLabel: "Brand Name",
                          isEnabled: !startLoading,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: EmailFormField(
                          cubit: cubit.brandEmailCubit,
                          labelText: "Brand Email",
                          isEnabled: !startLoading,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: PhoneFormField(
                          cubit: cubit.brandPhoneCubit,
                          labelText: "Brand Phone",
                          isEnabled: !startLoading,
                          fullFormContextForFocusNodes: willPopContext,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: NotesOrDescriptionTextField(
                          controller: cubit.brandDescriptionController,
                          enable: !startLoading,
                          label: 'Brand description...',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: BlocSelector<CreateBrandCubit, CreateBrandStates, LocationModel>(
                          selector: (CreateBrandStates state) => LocationModel(
                            userTextLocation: state.userTextLocation,
                            isVerifiedLocation: state.isVerifiedLocation,
                          ),
                          builder:
                              (
                                BuildContext locationBuilderContext,
                                LocationModel userLocationModel,
                              ) {
                                return Column(
                                  children: [
                                    ShakeWidget(
                                      shake: cubit.locationShake,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Location',
                                            style:
                                                TextStyles.font17Regular(
                                                  context:
                                                      locationBuilderContext,
                                                ).copyWith(
                                                  color:
                                                      userLocationModel
                                                          .isVerifiedLocation
                                                      ? ColorManager.themeReverseColor(
                                                          context:
                                                              locationBuilderContext,
                                                        )
                                                      : startLoading
                                                      ? ColorManager.themeReverseColor(
                                                          context:
                                                              locationBuilderContext,
                                                        )
                                                      : ColorManager.error(
                                                          context:
                                                              locationBuilderContext,
                                                        ),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: SharedButton(
                                            text: cubit.brandLocation == null
                                                ? 'Set Now'
                                                : "Successfully selected",
                                            func: startLoading
                                                ? null
                                                : cubit.brandLocation == null
                                                ? () async {
                                                    final result =
                                                        await navigateContext.push(
                                                          Routes.mapScreen,
                                                          extra:
                                                              GoogleMapScreenModel(
                                                                initialLocation:
                                                                    null,
                                                                isCreateAccount:
                                                                    true,
                                                              ),
                                                        );

                                                    if (result != null &&
                                                        result is SetModel) {
                                                      cubit.selectLocation(
                                                        selectedLocation:
                                                            result.userLocation,
                                                        selectedTextLocation:
                                                            result
                                                                .userTextLocation,
                                                      );
                                                    }
                                                  }
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (cubit.brandLocation != null)
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Container(
                                            height: 27.r,
                                            width: 27.r,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                            ),
                                            clipBehavior:
                                                Clip.antiAliasWithSaveLayer,
                                            child: MaterialButton(
                                              minWidth: 0,
                                              padding: EdgeInsets.zero,
                                              onPressed: startLoading
                                                  ? null
                                                  : () {
                                                      cubit
                                                          .cancelSelectedLocation();
                                                    },
                                              child: Icon(
                                                Icons.close,
                                                color: ColorManager.grey(
                                                  context:
                                                      locationBuilderContext,
                                                ),
                                                size: 24.r,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 2),
                                          Expanded(
                                            child: SizedBox(
                                              height: 40.h,
                                              width: double.infinity,
                                              child: IfTextBigThenSlide(
                                                text: userLocationModel
                                                    .userTextLocation!,
                                                textStyle:
                                                    TextStyles.font18Regular(
                                                      context:
                                                          locationBuilderContext,
                                                    ),
                                                ifTextIsNotBig:
                                                    TextPositionIfNotSliding
                                                        .center,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    SizedBox(height: 8.h),
                                  ],
                                );
                              },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: LabeledContainer(
                          title: "Delivery Section",
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Delivery Period : "),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: TextFormField(
                                      decoration: InputDecoration(
                                        hintText: "10:00 AM",
                                      ),
                                    ),
                                  ),
                                  Text("to : "),
                                  Expanded(
                                    child: TextFormField(
                                      decoration: InputDecoration(
                                        hintText: "10:00 PM",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Delivery Fee : "),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: TextFormField(
                                      decoration: InputDecoration(
                                        hintText: "0.0",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              BlocSelector<
                                CreateBrandCubit,
                                CreateBrandStates,
                                LocationModel
                              >(
                                selector: (CreateBrandStates state) =>
                                    LocationModel(
                                      userTextLocation: state.userTextLocation,
                                      isVerifiedLocation:
                                          state.isVerifiedLocation,
                                    ),
                                builder:
                                    (
                                      BuildContext locationBuilderContext,
                                      LocationModel userLocationModel,
                                    ) {
                                      return Column(
                                        children: [
                                          ShakeWidget(
                                            shake: cubit.locationShake,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Delivery Zone : ',
                                                  style:
                                                      TextStyles.font17Regular(
                                                        context:
                                                            locationBuilderContext,
                                                      ).copyWith(
                                                        color:
                                                            userLocationModel
                                                                .isVerifiedLocation
                                                            ? ColorManager.themeReverseColor(
                                                                context:
                                                                    locationBuilderContext,
                                                              )
                                                            : startLoading
                                                            ? ColorManager.themeReverseColor(
                                                                context:
                                                                    locationBuilderContext,
                                                              )
                                                            : ColorManager.error(
                                                                context:
                                                                    locationBuilderContext,
                                                              ),
                                                      ),
                                                ),
                                                Expanded(
                                                  child: SharedButton(
                                                    text:
                                                        cubit.brandLocation ==
                                                            null
                                                        ? 'Set Now'
                                                        : "Successfully selected",
                                                    func: startLoading
                                                        ? null
                                                        : cubit.brandLocation ==
                                                              null
                                                        ? () async {
                                                            final result = await navigateContext.push(
                                                              Routes.mapScreen,
                                                              extra: GoogleMapScreenModel(
                                                                initialLocation:
                                                                    null,
                                                                isCreateAccount:
                                                                    true,
                                                              ),
                                                            );

                                                            if (result !=
                                                                    null &&
                                                                result
                                                                    is SetModel) {
                                                              cubit.selectLocation(
                                                                selectedLocation:
                                                                    result
                                                                        .userLocation,
                                                                selectedTextLocation:
                                                                    result
                                                                        .userTextLocation,
                                                              );
                                                            }
                                                          }
                                                        : null,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: SharedButton(
                                text: "create brand",
                                func: () {},
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                BlocSelector<CreateBrandCubit, CreateBrandStates, bool>(
                  selector: (CreateBrandStates state) => state.submitting,
                  builder: (_, bool submitting) {
                    return ConditionalBuilder(
                      condition: submitting,
                      builder: (_) => Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: Colors.black45,
                        child: LoadingDialog(
                          title: "Please wait...",
                          message: "Submitting product",
                        ),
                      ),
                      fallback: (_) => SizedBox.shrink(),
                    );
                  },
                ),
              ],
            ),
          ),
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

class LabeledContainer extends StatelessWidget {
  final String title;
  final Widget child;

  const LabeledContainer({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          margin: const EdgeInsets.only(top: 10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        ),

        Positioned(
          left: 12,
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            color: Colors.white,
            child: Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }
}

// class PickerDialogStyle {
//   final Color? backgroundColor;
//
//   final TextStyle? countryCodeStyle;
//
//   final TextStyle? countryNameStyle;
//
//   final Widget? listTileDivider;
//
//   final EdgeInsets? listTilePadding;
//
//   final EdgeInsets? padding;
//
//   final Color? searchFieldCursorColor;
//
//   final InputDecoration? searchFieldInputDecoration;
//
//   final EdgeInsets? searchFieldPadding;
//
//   final double? width;
//
//   PickerDialogStyle({
//     this.backgroundColor,
//     this.countryCodeStyle,
//     this.countryNameStyle,
//     this.listTileDivider,
//     this.listTilePadding,
//     this.padding,
//     this.searchFieldCursorColor,
//     this.searchFieldInputDecoration,
//     this.searchFieldPadding,
//     this.width,
//   });
// }
//
// class CountryPickerDialog extends StatefulWidget {
//   final List<Country> countryList;
//   final Country selectedCountry;
//   final ValueChanged<Country> onCountryChanged;
//   final String searchText;
//   final List<Country> filteredCountries;
//   final PickerDialogStyle? style;
//   final String languageCode;
//
//   const CountryPickerDialog({
//     Key? key,
//     required this.searchText,
//     required this.languageCode,
//     required this.countryList,
//     required this.onCountryChanged,
//     required this.selectedCountry,
//     required this.filteredCountries,
//     this.style,
//   }) : super(key: key);
//
//   @override
//   _CountryPickerDialogState createState() => _CountryPickerDialogState();
// }
//
// class _CountryPickerDialogState extends State<CountryPickerDialog> {
//   late List<Country> _filteredCountries;
//   late Country _selectedCountry;
//
//   @override
//   void initState() {
//     _selectedCountry = widget.selectedCountry;
//     _filteredCountries = widget.filteredCountries.toList()
//       ..sort(
//             (a, b) => a.localizedName(widget.languageCode).compareTo(b.localizedName(widget.languageCode)),
//       );
//
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final mediaWidth = MediaQuery.of(context).size.width;
//     final width = widget.style?.width ?? mediaWidth;
//     const defaultHorizontalPadding = 40.0;
//     const defaultVerticalPadding = 24.0;
//     return Dialog(
//       insetPadding: EdgeInsets.symmetric(
//           vertical: defaultVerticalPadding,
//           horizontal: mediaWidth > (width + defaultHorizontalPadding * 2)
//               ? (mediaWidth - width) / 2
//               : defaultHorizontalPadding),
//       backgroundColor: widget.style?.backgroundColor,
//       child: Container(
//         padding: widget.style?.padding ?? const EdgeInsets.all(10),
//         child: Column(
//           children: <Widget>[
//             Padding(
//               padding: widget.style?.searchFieldPadding ?? const EdgeInsets.all(0),
//               child: TextField(
//                 cursorColor: widget.style?.searchFieldCursorColor,
//                 decoration: widget.style?.searchFieldInputDecoration ??
//                     InputDecoration(
//                       suffixIcon: const Icon(Icons.search),
//                       labelText: widget.searchText,
//                     ),
//                 onChanged: (value) {
//                   _filteredCountries = widget.countryList.stringSearch(value)
//                     ..sort(
//                           (a, b) => a.localizedName(widget.languageCode).compareTo(b.localizedName(widget.languageCode)),
//                     );
//                   if (mounted) setState(() {});
//                 },
//               ),
//             ),
//             const SizedBox(height: 20),
//             Expanded(
//               child: ListView.builder(
//                 shrinkWrap: true,
//                 itemCount: _filteredCountries.length,
//                 itemBuilder: (ctx, index) => Column(
//                   children: <Widget>[
//                     ListTile(
//                       leading: kIsWeb
//                           ? Image.asset(
//                         'assets/flags/${_filteredCountries[index].code.toLowerCase()}.png',
//                         package: 'intl_phone_field',
//                         width: 32,
//                       )
//                           : Text(
//                         _filteredCountries[index].flag,
//                         style: const TextStyle(fontSize: 18),
//                       ),
//                       contentPadding: widget.style?.listTilePadding,
//                       title: Text(
//                         _filteredCountries[index].localizedName(widget.languageCode),
//                         style: widget.style?.countryNameStyle ?? const TextStyle(fontWeight: FontWeight.w700),
//                       ),
//                       trailing: Text(
//                         '+${_filteredCountries[index].dialCode}',
//                         style: widget.style?.countryCodeStyle ?? const TextStyle(fontWeight: FontWeight.w700),
//                       ),
//                       onTap: () {
//                         _selectedCountry = _filteredCountries[index];
//                         widget.onCountryChanged(_selectedCountry);
//                         Navigator.of(context).pop();
//                       },
//                     ),
//                     widget.style?.listTileDivider ?? const Divider(thickness: 1),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
