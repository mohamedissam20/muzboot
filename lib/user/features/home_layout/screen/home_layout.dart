import 'dart:io';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/controller/app_states.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

import '../../../core/utils/text_styles.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/components/loading_dialog.dart';
import '../../../core/components/if_text_big_then_slide.dart';
import '../controller/home_layout_cubit.dart';
import '../controller/home_layout_states.dart';

class HomeLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const HomeLayout({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext navigationContext) {
    HomeLayoutCubit cubit = navigationContext.read<HomeLayoutCubit>();

    final int currentIndex = navigationShell.currentIndex;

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
                              navigationContext.push(
                                AuthenticationRoutePaths.registerScreen,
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
                                        condition:
                                            !cubit.guestMode &&
                                            AppConstants.user != null,
                                        builder: (_) => GestureDetector(
                                          onTap: () async {
                                            final result =
                                                await navigationContext.push(
                                                  Routes.editProfileScreen,
                                                );

                                            if (result != null &&
                                                result
                                                    is HomeLayoutValuesModel) {
                                              AppConstants.appCubit
                                                  .setNameAndImage(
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
                                        AppStates,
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
                                        cubit.authenticationUserEntity?.email ??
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
                                      navigationContext.push(
                                        AuthenticationRoutePaths.registerScreen,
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
                                              break;

                                            case (1):
                                              final result =
                                                  await navigationContext.push(
                                                    Routes.mapScreen,
                                                    extra: {
                                                      'dontUpdateRemotely': false,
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
                                                      is LocationLatLngAndDisplayNameEntity) {
                                                AppConstants.appCubit
                                                    .setUserLocation(
                                                      latLng: LatLng(
                                                        result.lat as double,
                                                        result.lon as double,
                                                      ),
                                                      writtenLocation:
                                                          result.displayName,
                                                    );
                                              }

                                            case (2):
                                              navigationContext.push(
                                                Routes.cartScreen,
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
                                            AppConstants.appCubit
                                                .brightnessToggle();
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
                                        onTap: () async {
                                          Navigator.pop(
                                            dialogBuilderContext,
                                          );
                                          final String? logoutRoute =
                                          await AppConstants
                                              .appCubit
                                              .logout();
                                          if (logoutRoute == null) {
                                            return;
                                          }
                                          RouteSessionResetManager.resetTo(logoutRoute);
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
                          if (!cubit.guestMode && AppConstants.user != null)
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
                                        child: BlocSelector<AppCubit, AppStates, String?>(
                                          selector: (AppStates state) =>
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
                                // Padding(
                                //   padding: EdgeInsetsDirectional.symmetric(
                                //     horizontal: 10.r,
                                //   ),
                                //   child: SharedButton(
                                //     text: "Logout",
                                //     func: () {
                                //       showDialog(
                                //         barrierDismissible: false,
                                //         context: context,
                                //         builder:
                                //             (
                                //               BuildContext dialogBuilderContext,
                                //             ) => AlertDialog(
                                //               shape: RoundedRectangleBorder(
                                //                 borderRadius:
                                //                     BorderRadius.circular(20.r),
                                //               ),
                                //               backgroundColor:
                                //                   ColorManager.themeSameColor(
                                //                     context:
                                //                         dialogBuilderContext,
                                //                   ),
                                //               title: Text(
                                //                 'WARNING',
                                //                 style: TextStyles.font24Bold(
                                //                   context: dialogBuilderContext,
                                //                 ),
                                //               ),
                                //               content: Text(
                                //                 "Are you sure that you want to logout ?",
                                //                 maxLines: 3,
                                //                 overflow: TextOverflow.ellipsis,
                                //                 style: TextStyles.font20Regular(
                                //                   context: dialogBuilderContext,
                                //                 ),
                                //               ),
                                //               actions: [
                                //                 GestureDetector(
                                //                   onTap: () {
                                //                     Navigator.pop(
                                //                       dialogBuilderContext,
                                //                     ); // Close the dialog
                                //                   },
                                //                   child: Text(
                                //                     'cancel',
                                //                     style:
                                //                         TextStyles.font20Bold(
                                //                           context:
                                //                               dialogBuilderContext,
                                //                         ).copyWith(
                                //                           color: Colors.green,
                                //                         ),
                                //                   ),
                                //                 ),
                                //                 SizedBox(width: 5),
                                //                 GestureDetector(
                                //                   onTap: () async {
                                //                     Navigator.pop(
                                //                       dialogBuilderContext,
                                //                     );
                                //                     final String? logoutRoute =
                                //                         await AppConstants
                                //                             .appCubit
                                //                             .logout();
                                //                     if (logoutRoute == null) {
                                //                       return;
                                //                     }
                                //                     RouteSessionResetManager.resetTo(logoutRoute);
                                //                   },
                                //                   child: Text(
                                //                     'yes',
                                //                     style:
                                //                         TextStyles.font20Bold(
                                //                           context:
                                //                               dialogBuilderContext,
                                //                         ).copyWith(
                                //                           color: Colors.green,
                                //                         ),
                                //                   ),
                                //                 ),
                                //               ],
                                //             ),
                                //       );
                                //     },
                                //   ),
                                // ),
                                SizedBox(height: 10.h),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                body: navigationShell,
                bottomNavigationBar: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      16.w,
                      8.h,
                      16.w,
                      10.h,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28.r),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.white.withValues(alpha: .08)
                                : Colors.white.withValues(alpha: .20),
                            borderRadius: BorderRadius.circular(28.r),
                            border: Border.all(
                              color: Colors.white.withValues(
                                alpha:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? .18
                                    : .48,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: .10),
                                blurRadius: 20.r,
                                offset: Offset(0, 6.h),
                              ),
                            ],
                          ),
                          child: GNav(
                            selectedIndex: currentIndex,
                            onTabChange: _goToBranch,
                            haptic: true,
                            gap: 5.w,
                            iconSize: 21.r,
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 13.h,
                            ),
                            duration: const Duration(milliseconds: 380),
                            curve: Curves.easeOutCubic,
                            color: ColorManager.themeReverseColor(
                              context: context,
                            ).withValues(alpha: .56),
                            activeColor: ColorManager.appMainColor(
                              context: context,
                            ),
                            tabBackgroundGradient: LinearGradient(
                              begin: AlignmentDirectional.topStart,
                              end: AlignmentDirectional.bottomEnd,
                              colors: [
                                Colors.white.withValues(alpha: .26),
                                Colors.white.withValues(alpha: .10),
                              ],
                            ),
                            tabBorderRadius: 22.r,
                            tabShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: .16),
                                blurRadius: 10.r,
                              ),
                            ],
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            tabs: _navigationTabs(
                              navigationShell.route.branches.length,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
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
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _goToBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  List<GButton> _navigationTabs(int branchCount) {
    const icons = [
      Icons.home_rounded,
      Icons.favorite_rounded,
      Icons.chat_bubble_rounded,
      Icons.shopping_bag_rounded,
      Icons.person_rounded,
      Icons.grid_view_rounded,
    ];
    const labels = ['Home', 'Favorites', 'Chats', 'Orders', 'Profile', 'More'];
    final compact = branchCount > 4;

    return List.generate(
      branchCount,
      (index) => GButton(
        icon: icons[index % icons.length],
        text: compact ? '' : labels[index % labels.length],
        semanticLabel: labels[index % labels.length],
      ),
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
