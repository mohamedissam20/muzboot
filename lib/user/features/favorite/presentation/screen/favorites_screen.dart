import 'dart:io';

import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/features/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/features/app_cubit/controller/app_states.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/utils/constants.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/features/favorite/presentation/controller/favorite_states.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:shopping/user/core/features/item/presentation/offer/offer_builder/offer_builder.dart';

import '../../../../core/utils/color_manager.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/features/item/presentation/product/product_builder/product_builder.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import '../controller/favorite_cubit.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    FavoriteCubit cubit = navigationContext.read<FavoriteCubit>();

    AppCubit appCubit = navigationContext.read<AppCubit>();

    appCubit.cleanFavoritesScreen();

    return BlocSelector<FavoriteCubit, FavoriteStates, LoadingState>(
      selector: (FavoriteStates state) => state.loadingState,
      builder: (BuildContext homeContext, LoadingState loadingState) {
        if (loadingState is Loading) {
          return const Center(child: CircularProgressIndicator());
        } else if (loadingState is SuccessfulLoading) {
          return RefreshIndicator(
            onRefresh: () async {
              cubit.fake = 0;
              await cubit.getLikedItems();
            },
            child: ConditionalBuilder(
              condition: Constants.user == null,
              builder: (_) => Column(
                children: [
                  Text(
                    "No data to show, please join us",
                    style: TextStyles.font24Regular(context: navigationContext),
                  ),
                  SharedButton(
                    text: "Join us",
                    func: () {
                      navigationContext.push(
                        Routes.registerScreen,
                        extra: true,
                      );
                    },
                  ),
                ],
              ),
              fallback: (_) => BlocSelector<AppCubit, AppStates, List<RealValuesAbstractClass>>(
                selector: (AppStates state) => state.likedItems,
                builder:
                    (
                      BuildContext listContext,
                      List<RealValuesAbstractClass> likedItems,
                    ) {
                      return ConditionalBuilder(
                        condition: likedItems.isNotEmpty,
                        builder: (_) => SingleChildScrollView(
                          physics: AlwaysScrollableScrollPhysics(),
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsetsDirectional.only(
                                  start: 11.w,
                                  end: 11.w,
                                  top: 8.w,
                                  bottom: 8.w,
                                ),
                                child: MasonryGridView.count(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 8.r,
                                  crossAxisSpacing: 11.w,
                                  itemBuilder:
                                      (
                                        BuildContext productBuilderContext,
                                        int index,
                                      ) {
                                        if (likedItems[index]
                                            is ProductWithRealValues) {
                                          final ProductWithRealValues product =
                                              likedItems[index]
                                                  as ProductWithRealValues;
                                          return ProductBuilder(
                                            product: product,
                                            isUserScreen: true,
                                          );
                                        } else if (likedItems[index]
                                            is OfferWithRealProductsValues) {
                                          final OfferWithRealProductsValues
                                          offer =
                                              likedItems[index]
                                                  as OfferWithRealProductsValues;
                                          return OfferBuilder(
                                            offer: offer,
                                            isUserScreen: true,
                                          );
                                        } else {
                                          return SizedBox.shrink();
                                        }
                                      },
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: likedItems.length,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.symmetric(
                                  vertical: 8.r,
                                ),
                                child:
                                    BlocSelector<
                                      FavoriteCubit,
                                      FavoriteStates,
                                      LoadMoreButtonStatus?
                                    >(
                                      selector: (FavoriteStates state) =>
                                          state.loadMoreButtonStatus,
                                      builder:
                                          (
                                            BuildContext buttonBuilder,
                                            LoadMoreButtonStatus?
                                            loadMoreButtonStatus,
                                          ) {
                                            if (loadMoreButtonStatus
                                                is ShowButton) {
                                              if (likedItems.length < 5) {
                                                cubit.loadMoreItems();
                                              }

                                              return SharedButton(
                                                text: "Load More",
                                                func: () async {
                                                  await cubit.loadMoreItems();
                                                },
                                              );
                                            } else if (loadMoreButtonStatus
                                                is HideButton) {
                                              return SizedBox.shrink();
                                            } else if (loadMoreButtonStatus
                                                is LoadingButton) {
                                              return Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    width: double.infinity,
                                                  ),
                                                  Platform.isIOS
                                                      ? CupertinoActivityIndicator()
                                                      : CircularProgressIndicator(),
                                                ],
                                              );
                                            } else if (loadMoreButtonStatus
                                                is ErrorButton) {
                                              return Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    width: double.infinity,
                                                  ),
                                                  Text(
                                                    loadMoreButtonStatus
                                                        .message,
                                                    style:
                                                        TextStyles.font25Regular(
                                                          context:
                                                              buttonBuilder,
                                                        ).copyWith(
                                                          color:
                                                              ColorManager.grey(
                                                                context:
                                                                    buttonBuilder,
                                                              ),
                                                        ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () async {
                                                      await cubit
                                                          .loadMoreItems();
                                                    },
                                                    child: Icon(
                                                      Icons.refresh,
                                                      size: 20.r,
                                                      color:
                                                          ColorManager.themeReverseColor(
                                                            context:
                                                                homeContext,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            } else {
                                              return SizedBox.shrink();
                                            }
                                          },
                                    ),
                              ),
                            ],
                          ),
                        ),
                        fallback: (BuildContext context) => Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: double.infinity),
                            Text(
                              "No Liked Products",
                              style: TextStyles.font25Regular(context: context)
                                  .copyWith(
                                    color: ColorManager.grey(context: context),
                                  ),
                            ),
                          ],
                        ),
                      );
                    },
              ),
            ),
          );
        } else if (loadingState is FailureLoading) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  loadingState.message,
                  style: TextStyles.font14Regular(context: homeContext),
                  textAlign: TextAlign.center,
                ),
                GestureDetector(
                  onTap: () async {
                    cubit.fake = 0;
                    await cubit.getLikedItems();
                  },
                  child: Icon(
                    Icons.refresh,
                    size: 20.r,
                    color: ColorManager.themeReverseColor(context: homeContext),
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
