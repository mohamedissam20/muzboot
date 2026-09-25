import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/controller/app_states.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';

import '../../../core/utils/text_styles.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/components/loading_dialog.dart';
import '../../google_maps/domain/entities/chosen_location_latlng_adn_text_entity.dart';
import '../../../core/components/if_text_big_then_slide.dart';
import '../controller/home_layout_cubit.dart';
import '../controller/home_layout_states.dart';

class HomeLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const HomeLayout({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext navigationContext) {
    HomeLayoutCubit cubit = navigationContext.read<HomeLayoutCubit>();

    final String location = GoRouterState.of(navigationContext).uri.toString();
    int currentIndex;
    if (location.startsWith(Routes.homeScreen)) {
      currentIndex = 0;
    } else {
      currentIndex = 1;
    }

    return BlocSelector<HomeLayoutCubit, HomeLayoutStates, LoadingState>(
      selector: (HomeLayoutStates state) => state.loadingState,
      builder: (BuildContext context, LoadingState loadingState) {
        if (loadingState is Loading) {
          return Scaffold(
            body: const Center(child: CircularProgressIndicator()),
          );
        } else if (loadingState is SuccessfulLoading) {
          return Stack(
            children: [
              Scaffold(
                key: cubit.scaffoldKey,
                appBar: AppBar(
                  title: Text(cubit.titles[currentIndex]),
                  leading: IconButton(
                    onPressed: () {
                      cubit.scaffoldKey.currentState?.openDrawer();
                    },
                    padding: EdgeInsetsDirectional.zero,
                    icon: Icon(
                      Icons.person,
                      size: 24.r,
                      color: ColorManager.appMainColor(
                        context: navigationContext,
                      ),
                    ),
                  ),
                  actions: cubit.guestMode == false
                      ? null
                      : [
                          GestureDetector(
                            onTap: () {
                              navigationContext.trackedPush(
                                Routes.registerScreen,
                                extra: true,
                              );
                            },
                            child: Text(
                              "Join Us?",
                              style: TextStyles.font20Regular(context: context)
                                  .copyWith(
                                    color: ColorManager.appMainColor(
                                      context: context,
                                    ),
                                  ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                        ],
                ),
                drawer: SafeArea(
                  child: Drawer(
                    backgroundColor: ColorManager.backgroundColor(
                      context: navigationContext,
                    ),
                    width: MediaQuery.sizeOf(navigationContext).width * 0.8,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Container(
                            height: 210.h,
                            decoration: BoxDecoration(
                              color: ColorManager.appMainColor(
                                context: navigationContext,
                              ),
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(20.r),
                                bottomRight: Radius.circular(20.r),
                              ),
                            ),
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            child: Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: 10.r,
                                vertical: 10.r,
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(width: 38.r, height: 38.r),
                                      Text(
                                        "Profile",
                                        style: TextStyles.font24Regular(
                                          context: navigationContext,
                                        ),
                                      ),
                                      ConditionalBuilder(
                                        condition: !cubit.guestMode,
                                        builder: (_) => GestureDetector(
                                          onTap: () async {
                                            final result =
                                                await navigationContext.trackedPush(
                                                  Routes.editProfileScreen,
                                                );

                                            if (result != null &&
                                                result
                                                    is HomeLayoutValuesModel) {
                                              AppConstants.appCubit.setNameAndImage(
                                                firstname: result.firstname,
                                                lastname: result.lastname,
                                                image: result.image,
                                              );
                                            }
                                          },
                                          child: Container(
                                            width: 38.r,
                                            height: 38.r,
                                            decoration: BoxDecoration(
                                              color:
                                                  ColorManager.themeReverseColor(
                                                    context: navigationContext,
                                                  ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            clipBehavior:
                                                Clip.antiAliasWithSaveLayer,
                                            child: Icon(
                                              Icons.edit,
                                              color:
                                                  ColorManager.themeSameColor(
                                                    context: navigationContext,
                                                  ),
                                              size: 24.r,
                                            ),
                                          ),
                                        ),
                                        fallback: (_) =>
                                            SizedBox(width: 38.r, height: 38.r),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      BlocSelector<
                                        AppCubit,
                                        AppStates,
                                        String?
                                      >(
                                        selector: (AppStates state) =>
                                            state.image,
                                        builder:
                                            (
                                              BuildContext imageBuilderContext,
                                              String? userImage,
                                            ) {
                                              return Container(
                                                height: 100.r,
                                                width: 100.r,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color:
                                                      ColorManager.themeReverseColor(
                                                        context:
                                                            navigationContext,
                                                      ),
                                                ),
                                                clipBehavior:
                                                    Clip.antiAliasWithSaveLayer,
                                                child: userImage == null
                                                    ? Image(
                                                        image: AssetImage(
                                                          "assets/images/profile.jpg",
                                                        ),
                                                        fit: BoxFit.cover,
                                                      )
                                                    : CachedNetworkImage(
                                                        imageUrl: userImage,
                                                        fit: BoxFit.cover,
                                                        placeholder:
                                                            (
                                                              context,
                                                              url,
                                                            ) => Center(
                                                              child:
                                                                  Platform.isIOS
                                                                  ? CupertinoActivityIndicator()
                                                                  : CircularProgressIndicator(),
                                                            ),
                                                        errorWidget:
                                                            (
                                                              context,
                                                              url,
                                                              error,
                                                            ) => Center(
                                                              child: Icon(
                                                                Icons
                                                                    .broken_image,
                                                                size: 25.r,
                                                                color: ColorManager.grey(
                                                                  context:
                                                                      navigationContext,
                                                                ),
                                                              ),
                                                            ),
                                                      ),
                                              );
                                            },
                                      ),
                                      BlocSelector<
                                        AppCubit,
                                        AppStates ,
                                        GettingUserFullName
                                      >(
                                        selector: (AppStates state) =>
                                            GettingUserFullName(
                                              firstname: state.firstName,
                                              lastname: state.lastName,
                                            ),
                                        builder:
                                            (
                                              BuildContext
                                              fullNameBuilderContext,
                                              GettingUserFullName
                                              gettingUserFullName,
                                            ) {
                                              return Text(
                                                '${gettingUserFullName.firstname ?? "guest"} ${gettingUserFullName.lastname ?? "mode"}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyles.font20Regular(
                                                  context: navigationContext,
                                                ),
                                              );
                                            },
                                      ),
                                      Text(
                                        AppConstants.user?.email ??
                                            "guest@shopping.com",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            TextStyles.font12Regular(
                                              context: navigationContext,
                                            ).copyWith(
                                              color: ColorManager.grey(
                                                context: navigationContext,
                                              ),
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.all(10.r),
                            child: ConditionalBuilder(
                              condition: cubit.guestMode,
                              builder: (_) => Column(
                                children: [
                                  Text(
                                    "No data to show, please join us",
                                    style: TextStyles.font24Regular(
                                      context: navigationContext,
                                    ),
                                  ),
                                  SharedButton(
                                    text: "Join us",
                                    func: () {
                                      navigationContext.trackedPush(
                                        Routes.registerScreen,
                                        extra: true,
                                      );
                                    },
                                  ),
                                ],
                              ),
                              fallback: (_) => ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  final DrawerTapsModel drawerTap =
                                      DrawerTapsModel.fromJson(number: index);
                                  return Container(
                                    width: double.infinity,
                                    height: 50.h,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    clipBehavior: Clip.antiAliasWithSaveLayer,
                                    child: Material(
                                      color: ColorManager.appMainColor(
                                        context: navigationContext,
                                      ),
                                      child: InkWell(
                                        onTap: () async {
                                          switch (index) {
                                            case (0):
                                              print("Payment Methods");
                                              break;

                                            case (1):
                                              final result =
                                                  await navigationContext.trackedPush(
                                                    Routes.mapScreen,
                                                    extra: {
                                                      "initialLocation":
                                                          AppConstants
                                                                      .user!
                                                                      .lat ==
                                                                  null &&
                                                              AppConstants
                                                                      .user!
                                                                      .lng ==
                                                                  null
                                                          ? null
                                                          : LatLng(
                                                              AppConstants
                                                                  .user!
                                                                  .lat!
                                                                  .toDouble(),
                                                              AppConstants
                                                                  .user!
                                                                  .lng!
                                                                  .toDouble(),
                                                            ),
                                                    },
                                                  );

                                              if (result != null &&
                                                  result
                                                      is ChosenLocationLatLngAndTextEntity) {
                                                AppConstants.appCubit.setUserLocation(
                                                  latLng: result.latLngLocation,
                                                  writtenLocation:
                                                      result.textLocation,
                                                );
                                              }

                                            case (2):
                                              navigationContext.trackedPush(
                                                Routes.cartScreen,
                                              );
                                              break;

                                            case (5):
                                              navigationContext.trackedPush(
                                                Routes.chatScreen,
                                              );
                                              break;
                                          }
                                        },
                                        child: Padding(
                                          padding: EdgeInsets.all(8.0.r),
                                          child: Row(
                                            children: [
                                              Icon(
                                                drawerTap.icon,
                                                size: 24.r,
                                                color:
                                                    ColorManager.themeReverseColor(
                                                      context:
                                                          navigationContext,
                                                    ),
                                              ),
                                              SizedBox(width: 10.w),
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        drawerTap.label,
                                                        maxLines: 1,
                                                        textAlign:
                                                            TextAlign.start,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyles.font24Regular(
                                                          context:
                                                              navigationContext,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Icon(
                                                Icons.arrow_forward_ios,
                                                size: 24.r,
                                                color:
                                                    ColorManager.themeReverseColor(
                                                      context:
                                                          navigationContext,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                separatorBuilder: (context, index) =>
                                    index ==
                                        (DrawerTapsModel.drawerTaps.length - 1)
                                    ? const SizedBox(height: 0)
                                    : SizedBox(
                                        height: DrawerTapsModel
                                            .drawerTaps
                                            .length
                                            .toDouble(),
                                      ),
                                itemCount: DrawerTapsModel.drawerTaps.length,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.all(8.r),
                            child: Container(
                              width: double.infinity,
                              height: 1,
                              color: ColorManager.themeReverseColor(
                                context: navigationContext,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: 8.0.r,
                            ),
                            child: SizedBox(
                              height: 50.h,
                              width: double.infinity,
                              child: Row(
                                children: [
                                  Icon(
                                    Theme.of(navigationContext).brightness ==
                                            Brightness.light
                                        ? Icons.dark_mode
                                        : Icons.light_mode,
                                    size: 24.r,
                                    color: ColorManager.themeReverseColor(
                                      context: navigationContext,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "Theme mode",
                                            maxLines: 1,
                                            textAlign: TextAlign.start,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyles.font24Regular(
                                              context: navigationContext,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  BlocSelector<AppCubit, AppStates, bool>(
                                    selector: (AppStates state) =>
                                        state.isDarkTheme,
                                    builder: (_, bool isDarkTheme) {
                                      return Transform.scale(
                                        scale: 1.r,
                                        child: Switch(
                                          value: isDarkTheme,
                                          onChanged: (value) {
                                            AppConstants.appCubit.brightnessToggle();
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.all(8.r),
                            child: Container(
                              width: double.infinity,
                              height: 1,
                              color: ColorManager.themeReverseColor(
                                context: navigationContext,
                              ),
                            ),
                          ),
                          if (!cubit.guestMode)
                            Column(
                              children: [
                                Padding(
                                  padding: EdgeInsetsDirectional.symmetric(
                                    horizontal: 10.r,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child:
                                            BlocSelector<
                                              AppCubit,
                                              AppStates,
                                              String?
                                            >(
                                              selector:
                                                  (AppStates state) =>
                                                      state.writtenLocation,
                                              builder:
                                                  (
                                                    BuildContext
                                                    writtenLocationBuilderContext,
                                                    String? writtenLocation,
                                                  ) {
                                                    return SizedBox(
                                                      height: 40.h,
                                                      child: IfTextBigThenSlide(
                                                        text: writtenLocation!,
                                                        textStyle:
                                                            TextStyles.font21Bold(
                                                              context:
                                                                  navigationContext,
                                                            ).copyWith(
                                                              color: ColorManager.themeReverseColor(
                                                                context:
                                                                    navigationContext,
                                                              ),
                                                            ),
                                                        ifTextIsNotBig:
                                                            TextPositionIfNotSliding
                                                                .center,
                                                      ),
                                                    );
                                                  },
                                            ),
                                      ),
                                      Icon(
                                        Icons.location_on_sharp,
                                        color: ColorManager.themeReverseColor(
                                          context: navigationContext,
                                        ),
                                        size: 28.r,
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.all(8.r),
                                  child: Container(
                                    width: double.infinity,
                                    height: 1,
                                    color: ColorManager.themeReverseColor(
                                      context: navigationContext,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.symmetric(
                                    horizontal: 10.r,
                                  ),
                                  child: SharedButton(
                                    text: "Logout",
                                    func: () {
                                      showDialog(
                                        barrierDismissible: false,
                                        context: context,
                                        builder:
                                            (
                                              BuildContext dialogBuilderContext,
                                            ) => AlertDialog(
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20.r),
                                              ),
                                              backgroundColor:
                                                  ColorManager.themeSameColor(
                                                    context:
                                                        dialogBuilderContext,
                                                  ),
                                              title: Text(
                                                'WARNING',
                                                style: TextStyles.font24Bold(
                                                  context: dialogBuilderContext,
                                                ),
                                              ),
                                              content: Text(
                                                "Are you sure that you want to logout ?",
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyles.font20Regular(
                                                  context: dialogBuilderContext,
                                                ),
                                              ),
                                              actions: [
                                                GestureDetector(
                                                  onTap: () {
                                                    Navigator.pop(
                                                      dialogBuilderContext,
                                                    ); // Close the dialog
                                                  },
                                                  child: Text(
                                                    'cancel',
                                                    style:
                                                        TextStyles.font20Bold(
                                                          context:
                                                              dialogBuilderContext,
                                                        ).copyWith(
                                                          color: Colors.green,
                                                        ),
                                                  ),
                                                ),
                                                SizedBox(width: 5),
                                                GestureDetector(
                                                  onTap: () {
                                                    Navigator.pop(
                                                      dialogBuilderContext,
                                                    );
                                                    AppConstants.appCubit
                                                        .logout();
                                                  },
                                                  child: Text(
                                                    'yes',
                                                    style:
                                                        TextStyles.font20Bold(
                                                          context:
                                                              dialogBuilderContext,
                                                        ).copyWith(
                                                          color: Colors.green,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(height: 10.h),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                body: navigationShell,
                bottomNavigationBar: BottomNavigationBar(
                  currentIndex: currentIndex,
                  onTap: (index) {
                    navTracker.track(index == 0 ? Routes.homeScreen : Routes.favouriteScreen);
                    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex,);
                  },
                  items: [
                    BottomNavigationBarItem(
                      icon: currentIndex == 0
                          ? Icon(Icons.home)
                          : Icon(Icons.home_outlined),
                      label: "Home",
                    ),
                    BottomNavigationBarItem(
                      icon: currentIndex == 1
                          ? Icon(Icons.favorite)
                          : Icon(Icons.favorite_outline),
                      label: "favorite",
                    ),
                  ],
                ),
              ),
              BlocSelector<HomeLayoutCubit, HomeLayoutStates, bool>(
                selector: (HomeLayoutStates state) => state.logOuting,
                builder: (BuildContext selectorContext, bool startLoading) {
                  return ConditionalBuilder(
                    condition: startLoading,
                    builder: (_) => Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black45,
                      child: LoadingDialog(),
                    ),
                    fallback: (_) => SizedBox.shrink(),
                  );
                },
              ),
            ],
          );
        } else if (loadingState is FailureLoading) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    loadingState.message,
                    style: TextStyles.font14Regular(context: context),
                    textAlign: TextAlign.center,
                  ),
                  GestureDetector(
                    onTap: () async {
                      cubit.retry(isGuestMode: cubit.guestMode);
                    },
                    child: Icon(
                      Icons.refresh,
                      size: 20.r,
                      color: ColorManager.themeReverseColor(context: context),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class GettingUserFullName extends Equatable {
  final String? firstname;
  final String? lastname;

  const GettingUserFullName({required this.firstname, required this.lastname});

  @override
  List<Object?> get props => [firstname, lastname];
}
