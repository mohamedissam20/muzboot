import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/admin/core/routes.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_cubit.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/shared/Themes/color_manager.dart';
import 'package:shopping/shared/after_loading_custom_widget/after_loading_custom_widget.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/loading_dialog/loading_dialog.dart';
import 'package:shopping/shared/shared_button/shared_button.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/conditional_name_form_field.dart';
import 'package:shopping/shared/text_form_fields/email/email_form_field.dart';
import 'package:shopping/shared/text_form_fields/notes_or_description_text_field.dart';
import 'package:shopping/shared/text_form_fields/phone/phone_form_field.dart';
import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:shopping/shared/themes/text_styles.dart';
import 'package:shopping/user/features/authentication/presentation/create_account/screen/create_account_screen.dart';
import 'package:shopping/user/features/google_maps/presentation/map/screen/map_screen.dart';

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
                                  decoration: BoxDecoration(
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
                                backgroundColor: Colors.blue,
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
                        child: Row(
                          children: [
                            Expanded(
                              child: ConditionalNameFormField(
                                cubit: cubit.brandNameCubit,
                                fieldLabel: "Brand Name",
                                isEnabled: !startLoading,
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: EmailFormField(
                                cubit: cubit.brandEmailCubit,
                                fullPageContextForFocusNodes: willPopContext,
                                labelText: "Brand Email",
                                nextFocus: cubit.brandEmailCubit.focusNode,
                                isEnabled: !startLoading,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: PhoneFormField(
                                cubit: cubit.brandPhoneCubit,
                                labelText: "Brand Phone",
                                isEnabled: !startLoading,
                              ),
                            ),
                          ],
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
                    ],
                  ),
                ),
                // BlocSelector<CreateBrandCubit, CreateBrandStates, bool>(
                //   selector: (CreateBrandStates state) => state.submitting,
                //   builder: (_, bool submitting) {
                //     return ConditionalBuilder(
                //       condition: submitting,
                //       builder: (_) => Container(
                //         width: double.infinity,
                //         height: double.infinity,
                //         color: Colors.black45,
                //         child: LoadingDialog(
                //           title: "Please wait...",
                //           message: "Submitting product",
                //         ),
                //       ),
                //       fallback: (_) => SizedBox.shrink(),
                //     );
                //   },
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
