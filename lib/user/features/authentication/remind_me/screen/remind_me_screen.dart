import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/app_constants.dart';
import '../controller/remind_me_cubit.dart';
import '../controller/remind_me_states.dart';

class RemindMeScreen extends StatelessWidget {
  final UserDataEntity? userDataEntity;
  const RemindMeScreen({super.key, required this.userDataEntity});

  @override
  Widget build(BuildContext navigationContext) {
    RemindMeCubit cubit = navigationContext.read<RemindMeCubit>();

    return BlocListener<RemindMeCubit, RemindMeStates>(
      listener: (context, state) {
        if (state is FailureState && state.shouldGoToLogin) {
          showToast(text: state.failure.message, state: ToastStates.error);
          navigationContext.go(Routes.registerScreen);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text("Login info")),
        body: BlocSelector<RemindMeCubit, RemindMeStates, (bool, String?)>(
          selector: (RemindMeStates state) => (
            state.startLoading,
            state is FailureState ? state.failure.message : null,
          ),
          builder: (BuildContext builderContext, (bool, String?) viewState) {
            final bool startLoading = viewState.$1;
            final String? failureMessage = viewState.$2;
            return ConditionalBuilder(
              condition: startLoading,
              builder: (context) => Center(
                child: Platform.isIOS
                    ? CupertinoActivityIndicator()
                    : CircularProgressIndicator(),
              ),
              fallback: (context) => SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsetsDirectional.all(8.r),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      AuthenticationWidgets.logo(lottieName: 'remindMeLottie'),
                      AuthenticationWidgets.title(
                        context: context,
                        text: "Quick login",
                      ),
                      AuthenticationWidgets.body(
                        context: context,
                        text: "You can login with previously saved accounts",
                      ),
                      SizedBox(height: 8.h),
                      if (cubit.navigationUserDataEntity == null)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              failureMessage ?? 'Unable to load saved account.',
                              style: TextStyles.font14Regular(context: context),
                              textAlign: TextAlign.center,
                            ),
                            IconButton(
                              tooltip: 'Try again',
                              onPressed: () =>
                                  cubit.getUserData(userData: null),
                              icon: Icon(
                                Icons.refresh,
                                size: 20.r,
                                color: ColorManager.themeReverseColor(
                                  context: context,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        Slidable(
                          endActionPane: ActionPane(
                            motion: const StretchMotion(),
                            children: [
                              SlidableAction(
                                borderRadius: BorderRadius.circular(10.r),
                                backgroundColor: Colors.red,
                                label: "Delete",
                                onPressed: (context) async {
                                  final result = await cubit
                                      .removeSavedAccount();
                                  if (!result.savedAccountRemoved) {
                                    showToast(
                                      text:
                                          result
                                              .savedAccountRemovalFailure
                                              ?.message ??
                                          'Could not delete the saved account.',
                                      state: ToastStates.error,
                                    );
                                    return;
                                  }

                                  AppConstants.appCubit.clearAppData();
                                  if (result.sessionCleanupFailure != null) {
                                    showToast(
                                      text:
                                          'The saved account was deleted, but session cleanup failed: ${result.sessionCleanupFailure!.message}',
                                      state: ToastStates.warning,
                                    );
                                  }
                                  if (!navigationContext.mounted) return;
                                  navigationContext.go(Routes.registerScreen);
                                },
                              ),
                            ],
                          ),
                          key: cubit.key,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () async {
                                FocusScope.of(builderContext).unfocus();
                                final saveSessionResult = await AppConstants
                                    .cacheHelper
                                    .saveData(
                                      key: AppConstants.cacheHelper.isLoggedIn,
                                      value: true,
                                    );
                                if (saveSessionResult.isLeft()) {
                                  final failure = saveSessionResult
                                      .swap()
                                      .getOrElse(() => throw Exception());
                                  showToast(
                                    text:
                                        'Login succeeded, but this session could not be saved: ${failure.message}',
                                    state: ToastStates.warning,
                                  );
                                }
                                if (!navigationContext.mounted) return;
                                navigationContext.go(
                                  Routes.homeScreen,
                                  extra: cubit.navigationUserDataEntity,
                                );
                              },
                              child: Container(
                                height: 80.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(
                                    color: ColorManager.themeReverseColor(
                                      context: builderContext,
                                    ),
                                    width: 2,
                                  ),
                                ),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                child: Row(
                                  children: [
                                    SizedBox(width: 8.r),
                                    Container(
                                      width: 60.r,
                                      height: 60.r,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                      ),
                                      clipBehavior: Clip.antiAliasWithSaveLayer,
                                      child: cubit.image == null
                                          ? Image(
                                              image: AssetImage(
                                                "assets/images/profile.jpg",
                                              ),
                                              fit: BoxFit.cover,
                                            )
                                          : CachedNetworkImage(
                                              imageUrl: cubit.image!,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) => Center(
                                                child: Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      Center(
                                                        child: Icon(
                                                          Icons.broken_image,
                                                          size: 25.r,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                            ),
                                    ),
                                    SizedBox(width: 8.r),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            textAlign: TextAlign.start,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            cubit.name!,
                                            style: TextStyles.font20Regular(
                                              context: builderContext,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: 8.h),
                      SharedButton(
                        text: "Go To Login Page",
                        func: startLoading
                            ? null
                            : () {
                                AppConstants.appCubit.clearAppData();
                                navigationContext.go(Routes.registerScreen);
                              },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
