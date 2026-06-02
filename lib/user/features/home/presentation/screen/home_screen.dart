import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/controller/app_states.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/offer_builder/offer_builder.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/offer_bottom_sheet.dart';
import 'package:shopping/user/core/features/item/presentation/product/product_builder/product_builder.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/views/search_toggleable_view.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../../../core/utils/color_manager.dart';
import '../../../../core/utils/contains_arabic.dart';
import '../../../../core/utils/text_styles.dart';
import '../controller/home_cubit.dart';
import '../controller/home_states.dart';

class HomeScreen extends StatelessWidget with OfferBottomSheetMixin {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    HomeCubit cubit = navigationContext.read<HomeCubit>();
    return BlocSelector<HomeCubit, HomeStates, LoadingState>(
      selector: (HomeStates state) => state.loadingState,
      builder: (BuildContext selectorContext, LoadingState loadingState) {
        switch (loadingState) {
          case Loading():
            return const Center(child: CircularProgressIndicator());
          case FailureLoading():
            final message = (loadingState).message;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message,
                    style: TextStyles.font14Regular(context: selectorContext),
                    textAlign: TextAlign.center,
                  ),
                  GestureDetector(
                    onTap: () async {
                      await cubit.getHomeScreenData();
                    },
                    child: Icon(
                      Icons.refresh,
                      size: 20.r,
                      color: ColorManager.themeReverseColor(
                        context: selectorContext,
                      ),
                    ),
                  ),
                ],
              ),
            );
          case SuccessfulLoading():
            return RefreshIndicator(
              onRefresh: () async {
                await cubit.getHomeScreenData();
              },
              child: BlocSelector<HomeCubit, HomeStates, bool>(
                selector: (HomeStates state) => state.isSearchState,
                builder: (context, isSearchState) {
                  return SearchProductAndOffersBuilder(
                    onCancelPressed: cubit.cancelSearchState,
                    isSearchState: isSearchState,
                    child: SingleChildScrollView(
                      controller: cubit.scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              ClipPath(
                                clipper: CustomClipPath(),
                                child: Stack(
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      height: 150.r,
                                      color: ColorManager.appMainColor(
                                        context: navigationContext,
                                      ),
                                    ),
                                    Positioned(
                                      bottom: -60.r,
                                      left: 100.r,
                                      child: Opacity(
                                        opacity: .1,
                                        child: CircleAvatar(
                                          radius: 110.r,
                                          backgroundColor: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: -10.r,
                                      left: -50.r,
                                      child: Opacity(
                                        opacity: .1,
                                        child: CircleAvatar(
                                          radius: 130.r,
                                          backgroundColor: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                left: 0,
                                child:
                                    BlocSelector<AppCubit, AppStates, String?>(
                                      selector: (AppStates state) =>
                                          state.firstName,
                                      builder:
                                          (
                                            BuildContext
                                            firstnameBuilderContext,
                                            String? firstname,
                                          ) {
                                            return Text(
                                              "  Hi, $firstname!",
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .copyWith(
                                                    fontSize: 30.r,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            );
                                          },
                                    ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.r),
                          SizedBox(
                            width: MediaQuery.of(selectorContext).size.width,
                            child: ConditionalBuilder(
                              condition: cubit.banners.isNotEmpty,
                              builder: (_) => CarouselSlider(
                                items: cubit.banners
                                    .map(
                                      (banner) => GestureDetector(
                                        onTap: () {
                                          selectedOffer(
                                            pageContext: selectorContext,
                                            offer: banner.bannerOffer,
                                          );
                                        },
                                        child: CachedNetworkImage(
                                          imageUrl: banner.bannerImage,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          placeholder: (_, url) => Center(
                                            child: Platform.isIOS
                                                ? const CupertinoActivityIndicator()
                                                : const CircularProgressIndicator(),
                                          ),
                                          errorWidget: (_, url, error) =>
                                              Center(
                                                child: Icon(
                                                  Icons.broken_image,
                                                  size: 25.r,
                                                  color: ColorManager.grey(
                                                    context: selectorContext,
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
                                  autoPlayInterval: const Duration(seconds: 3),
                                  autoPlayAnimationDuration: const Duration(
                                    seconds: 1,
                                  ),
                                  autoPlayCurve: Curves.fastOutSlowIn,
                                  scrollDirection: Axis.horizontal,
                                ),
                              ),
                              fallback: (_) => IfTextBigThenSlide(
                                text: "No offers yet",
                                textStyle:
                                    TextStyles.font20Regular(
                                      context: selectorContext,
                                    ).copyWith(
                                      color: ColorManager.grey(
                                        context: selectorContext,
                                      ),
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
                              style: TextStyles.font20Bold(
                                context: selectorContext,
                              ),
                            ),
                          ),
                          SizedBox(height: 12.r),
                          SizedBox(
                            height: 130.r + (20.r * 1.2.r) + 40.r,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (BuildContext partitionContext, int index) => Row(
                                children: [
                                  SizedBox(width: 10.r),
                                  GestureDetector(
                                    onTap: () {
                                      navigationContext.trackedPush(
                                        Routes.brandsScreen,
                                        extra: cubit.partitions[index],
                                      );
                                    },
                                    child: Container(
                                      height: 130.r + (20.r * 1.2.r) + 14.r,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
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
                                            130.r /
                                                (130.r + (20.r * 1.2.r) + 14.r),
                                            130.r /
                                                (130.r + (20.r * 1.2.r) + 14.r),
                                            1,
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                ColorManager.themeReverseColor(
                                                  context: partitionContext,
                                                ).withValues(alpha: 0.1),
                                            blurRadius: 6,
                                            offset: const Offset(0, 3),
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
                                                      ? const CupertinoActivityIndicator()
                                                      : const CircularProgressIndicator(),
                                                ),
                                                errorWidget:
                                                    (
                                                      context,
                                                      url,
                                                      error,
                                                    ) => Center(
                                                      child: Icon(
                                                        Icons.broken_image,
                                                        size: 28.r,
                                                        color: ColorManager.grey(
                                                          context:
                                                              selectorContext,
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
                                              cubit
                                                  .partitions[index]
                                                  .partitionName,
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyles.font20Regular(
                                                context: selectorContext,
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
                              style: TextStyles.font20Bold(
                                context: selectorContext,
                              ),
                            ),
                          ),
                          SizedBox(height: 12.r),
                          ConditionalBuilder(
                            condition: cubit.topRated.isNotEmpty,
                            builder: (_) => SizedBox(
                              height: 305,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemBuilder:
                                    (BuildContext itemContext, int index) {
                                      final theItem = cubit.topRated[index];
                                      return Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (index == 0) SizedBox(width: 10.r),
                                          if (theItem
                                              is OfferWithRealProductsValues)
                                            OfferBuilder(
                                              offer: theItem,
                                              isUserScreen: true,
                                            ),
                                          if (theItem is ProductWithRealValues)
                                            ProductBuilder(
                                              product: theItem,
                                              isUserScreen: true,
                                            ),
                                          if (index ==
                                              cubit.topRated.length - 1)
                                            SizedBox(width: 10.r),
                                        ],
                                      );
                                    },
                                separatorBuilder: (_, index) =>
                                    SizedBox(width: 10.r),
                                itemCount: cubit.topRated.length,
                              ),
                            ),
                            fallback: (_) => IfTextBigThenSlide(
                              text: "No products yet",
                              textStyle:
                                  TextStyles.font20Regular(
                                    context: selectorContext,
                                  ).copyWith(
                                    color: ColorManager.grey(
                                      context: selectorContext,
                                    ),
                                  ),
                              ifTextIsNotBig: TextPositionIfNotSliding.center,
                            ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(
                              selectorContext,
                            ).padding.bottom.r,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
        }
      },
    );
  }
}

class CustomClipPath extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();

    final double h = size.height;
    final double w = size.width;

    void line({required Point<double> lineEndPoint}) =>
        path.lineTo(lineEndPoint.x, lineEndPoint.y);

    void curve({
      required Point<double> curveEndPoint,
      required Point<double> pointWhichCurveWillBeShiftedTo,
    }) => path.quadraticBezierTo(
      pointWhichCurveWillBeShiftedTo.x,
      pointWhichCurveWillBeShiftedTo.y,
      curveEndPoint.x,
      curveEndPoint.y,
    );

    void moveWithoutDrawing({required Point<double> point}) =>
        path.moveTo(point.x, point.y);

    // void closePath() => path.close;

    moveWithoutDrawing(point: Point(0, 0.2 * h));

    line(lineEndPoint: Point(0, 0.8 * h));

    curve(
      curveEndPoint: Point(0.5 * w, 0.8 * h),
      pointWhichCurveWillBeShiftedTo: Point(0.25 * w, 0.6 * h),
    );

    curve(
      curveEndPoint: Point(w, 0.8 * h),
      pointWhichCurveWillBeShiftedTo: Point(0.75 * w, h),
    );

    line(lineEndPoint: Point(w, 0.2 * h));

    curve(
      curveEndPoint: Point(0.5 * w, 0.2 * h),
      pointWhichCurveWillBeShiftedTo: Point(0.75 * w, 0.4 * h),
    );

    curve(
      curveEndPoint: Point(0, 0.2 * h),
      pointWhichCurveWillBeShiftedTo: Point(0.25 * w, 0),
    );

    moveWithoutDrawing(point: Point(0, 0.9555 * h));

    line(lineEndPoint: Point(0, h));

    line(lineEndPoint: Point(w, 0.0445 * h));

    line(lineEndPoint: Point(w, 0));

    line(lineEndPoint: Point(0, 0.9555 * h));

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
