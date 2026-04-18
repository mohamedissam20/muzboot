import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/features/item/presentation/offer/offer_builder/offer_builder.dart';
import 'package:shopping/user/core/features/item/presentation/product/product_builder/product_builder.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

import '../../../../../shared/utils/color_manager.dart';
import '../../../../../shared/utils/text_styles.dart';
import '../../../../../shared/app_constants.dart';
import '../../../../core/utils/constants.dart';
import '../../../../../shared/utils/contains_arabic.dart';
import '../controller/home_cubit.dart';
import '../controller/home_states.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    HomeCubit cubit = navigationContext.read<HomeCubit>();

    return BlocSelector<HomeCubit, HomeStates, LoadingState>(
      selector: (HomeStates state) => state.loadingState,
      builder: (BuildContext homeContext, LoadingState loadingState) {
        if (loadingState is Loading) {
          return const Center(child: CircularProgressIndicator());
        } else if (loadingState is SuccessfulLoading) {
          return RefreshIndicator(
            onRefresh: () async {
              await cubit.getHomeScreenData();
            },
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: 14.r),
                    child: Text(
                      "Special offers",
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyles.font20Bold(context: homeContext),
                    ),
                  ),
                  SizedBox(height: 12.r),
                  SizedBox(
                    width: MediaQuery.of(homeContext).size.width,
                    child: ConditionalBuilder(
                      condition: cubit.banners.isNotEmpty,
                      builder: (_) => CarouselSlider(
                        items: cubit.banners
                            .map(
                              (banner) => GestureDetector(
                                onTap: () {
                                  Constants.appCubit.selectedOffer(
                                    pageContext: homeContext,
                                    offer: banner.bannerOffer,
                                  );
                                },
                                child: CachedNetworkImage(
                                  imageUrl: banner.bannerImage,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  placeholder: (_, url) => Center(
                                    child: Platform.isIOS
                                        ? CupertinoActivityIndicator()
                                        : CircularProgressIndicator(),
                                  ),
                                  errorWidget: (_, url, error) => Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 25.r,
                                      color: ColorManager.grey(
                                        context: homeContext,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        options: CarouselOptions(
                          height: 153.6.w,
                          initialPage: 0,
                          viewportFraction: 0.8,
                          enlargeCenterPage: true,
                          enlargeFactor: 0.2,
                          enableInfiniteScroll: true,
                          reverse: false,
                          autoPlay: true,
                          autoPlayInterval: Duration(seconds: 3),
                          autoPlayAnimationDuration: Duration(seconds: 1),
                          autoPlayCurve: Curves.fastOutSlowIn,
                          scrollDirection: Axis.horizontal,
                        ),
                      ),
                      fallback: (_) => IfTextBigThenSlide(
                        text: "No offers yet",
                        textStyle:
                            TextStyles.font20Regular(
                              context: homeContext,
                            ).copyWith(
                              color: ColorManager.grey(context: homeContext),
                            ),
                        ifTextIsNotBig: TextPositionIfNotSliding.center,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.r),
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: 14.r),
                    child: Text(
                      "Partitions",
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyles.font20Bold(context: homeContext),
                    ),
                  ),
                  SizedBox(height: 12.r),
                  SizedBox(
                    height: 130.r + (20.r * 1.2.r) + 40.r,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (BuildContext partitionContext, int index) =>
                          Row(
                            children: [
                              SizedBox(width: 10.r),
                              GestureDetector(
                                onTap: () {
                                  navigationContext.push(
                                    Routes.brandsScreen,
                                    extra: cubit.partitions[index],
                                  );
                                },
                                child: Container(
                                  height: 130.r + (20.r * 1.2.r) + 14.r,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10.r),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white,
                                        Colors.white,
                                        ColorManager.appMainColorReverse(
                                          context: partitionContext,
                                        ),
                                        ColorManager.appMainColorReverse(
                                          context: partitionContext,
                                        ),
                                      ],
                                      stops: [
                                        0,
                                        130.r / (130.r + (20.r * 1.2.r) + 14.r),
                                        130.r / (130.r + (20.r * 1.2.r) + 14.r),
                                        1,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: ColorManager.themeReverseColor(
                                          context: partitionContext,
                                        ).withOpacity(.1),
                                        blurRadius: 6,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAliasWithSaveLayer,
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 130.r,
                                        child: AspectRatio(
                                          aspectRatio: 1,
                                          child: CachedNetworkImage(
                                            imageUrl: cubit
                                                .partitions[index]
                                                .partitionImage,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => Center(
                                              child: Platform.isIOS
                                                  ? CupertinoActivityIndicator()
                                                  : CircularProgressIndicator(),
                                            ),
                                            errorWidget:
                                                (context, url, error) => Center(
                                                  child: Icon(
                                                    Icons.broken_image,
                                                    size: 28.r,
                                                    color: ColorManager.grey(
                                                      context: homeContext,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 3.5.r),
                                      Container(
                                        padding: EdgeInsetsDirectional.only(
                                          start: 7.r,
                                          end: 7.r,
                                        ),
                                        child: Text(
                                          cubit.partitions[index].partitionName,
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyles.font20Regular(
                                            context: homeContext,
                                          ),
                                          textDirection:
                                              containsArabic(
                                                cubit
                                                    .partitions[index]
                                                    .partitionName,
                                              )
                                              ? TextDirection.rtl
                                              : TextDirection.ltr,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (index == cubit.partitions.length - 1)
                                SizedBox(width: 10.r),
                            ],
                          ),
                      itemCount: cubit.partitions.length,
                    ),
                  ),
                  SizedBox(height: 12.r),
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: 14.r),
                    child: Text(
                      "Top rated",
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyles.font20Bold(context: homeContext),
                    ),
                  ),
                  SizedBox(height: 12.r),
                  ConditionalBuilder(
                    condition: cubit.topRated.isNotEmpty,
                    builder: (_) => SizedBox(
                      height: 305,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (BuildContext itemContext, int index) {
                          final theItem = cubit.topRated[index];
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (index == 0) SizedBox(width: 10.r),
                              if (theItem is OfferWithRealProductsValues)
                                OfferBuilder(
                                  offer: theItem,
                                  isUserScreen: true,
                                ),
                              if (theItem is ProductWithRealValues)
                                ProductBuilder(
                                  product: theItem,
                                  isUserScreen: true,
                                ),
                              if (index == cubit.topRated.length - 1)
                                SizedBox(width: 10.r),
                            ],
                          );
                        },
                        separatorBuilder: (_, index) => SizedBox(width: 10.r),
                        itemCount: cubit.topRated.length,
                      ),
                    ),
                    fallback: (_) => IfTextBigThenSlide(
                      text: "No products yet",
                      textStyle: TextStyles.font20Regular(context: homeContext)
                          .copyWith(
                            color: ColorManager.grey(context: homeContext),
                          ),
                      ifTextIsNotBig: TextPositionIfNotSliding.center,
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(homeContext).padding.bottom.r),
                ],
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
                    await cubit.getHomeScreenData();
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
