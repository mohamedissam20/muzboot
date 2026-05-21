import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/widgets.dart';

import '../../../../../core/utils/app_constants.dart';
import '../controller/remind_me_cubit.dart';
import '../controller/remind_me_states.dart';

class RemindMeScreen extends StatelessWidget {
  const RemindMeScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    RemindMeCubit cubit = navigationContext.read<RemindMeCubit>();

    return BlocListener<RemindMeCubit, RemindMeStates>(
      listener: (context, state) {
        if (state is SuccessfulState) {
          navigationContext.trackedGo(Routes.homeScreen);
        }
        if (state is FailureState) {
          navigationContext.trackedGo(Routes.registerScreen);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text("Login info")),
        body: BlocSelector<RemindMeCubit, RemindMeStates, bool>(
          selector: (RemindMeStates state) => state.startLoading,
          builder: (BuildContext builderContext, bool startLoading) {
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
                      ConditionalBuilder(
                        condition: startLoading,
                        builder: (context) => Platform.isIOS
                            ? CupertinoActivityIndicator()
                            : CircularProgressIndicator(),
                        fallback: (context) {
                          if (cubit.name == null) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  cubit.failure!.message,
                                  style: TextStyles.font14Regular(
                                    context: context,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    cubit.getUserData();
                                  },
                                  child: Icon(
                                    Icons.refresh,
                                    size: 20.r,
                                    color: ColorManager.themeReverseColor(
                                      context: context,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }
                          return Slidable(
                            endActionPane: ActionPane(
                              motion: const StretchMotion(),
                              children: [
                                SlidableAction(
                                  borderRadius: BorderRadius.circular(10.r),
                                  backgroundColor: Colors.red,
                                  label: "Delete",
                                  onPressed: (context) {
                                    AppConstants.cacheHelper.removeData(
                                      key: AppConstants.cacheHelper.remindMe,
                                    );
                                    AppConstants.appCubit.logout();
                                  },
                                ),
                              ],
                            ),
                            key: cubit.key,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  FocusScope.of(builderContext).unfocus();
                                  AppConstants.cacheHelper.saveData(
                                    key: AppConstants.cacheHelper.isLoggedIn,
                                    value: true,
                                  );
                                  navigationContext.trackedGo(
                                    Routes.homeScreen,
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
                                        clipBehavior:
                                            Clip.antiAliasWithSaveLayer,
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
                          );
                        },
                      ),
                      SizedBox(height: 8.h),
                      SharedButton(
                        text: "Go To Login Page",
                        func: startLoading
                            ? null
                            : () {
                                AppConstants.user = null;
                                AppConstants.accessToken = null;
                                AppConstants.refreshToken = null;
                                AppConstants.appCubit.emit(
                                  AppConstants.appCubit.state.copyWith(
                                    likes: [],
                                    image: null,
                                    firstName: null,
                                    lastName: null,
                                    writtenLocation: null,
                                  ),
                                );
                                // to make logout animation not working because it will make comeFrom != null
                                navTracker.toPath = Routes.remindMeScreen;
                                navigationContext.trackedGo(
                                  Routes.registerScreen,
                                );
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
