import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/utils/text_styles.dart';
import 'package:shopping/user/core/features/item/presentation/product/product_builder/product_builder.dart';
import 'package:expandable/expandable.dart';
import '../../../../../../../shared/utils/color_manager.dart';
import '../../../../../../../shared/components/if_text_big_then_slide.dart';
import '../../../../domain/entities/cart_item_with_real_values.dart';

class OfferProductsList extends StatelessWidget {
  final CartOfferWithRealProductValues cartOffer;

  const OfferProductsList({super.key, required this.cartOffer});

  @override
  Widget build(BuildContext navigateContext) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(cartOffer.cartOfferEntity.offerProducts.length, (
          index,
        ) {
          final product =
              cartOffer.offerWithRealProductsValues.offerProducts[index];
          final cartProduct = cartOffer.cartOfferEntity.offerProducts[index];
          return Padding(
            padding: EdgeInsetsDirectional.only(
              start: index == 0 ? 8.w : 0,
              bottom: 8.r,
              end: 8.w,
            ),
            child: SizedBox(
              width: ProductBuilder.productWidth,
              child: Container(
                decoration: BoxDecoration(
                  color: ColorManager.backgroundColor(context: navigateContext),
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAliasWithSaveLayer,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        child: Stack(
                          children: [
                            CachedNetworkImage(
                              imageUrl: product.offerProduct.productImages![0],
                              width: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (_, __, ___) =>
                                  const Icon(Icons.broken_image),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.r,
                                  vertical: 2.r,
                                ),
                                color: Colors.yellowAccent,
                                child: Text(
                                  "x${product.offerProductOfferPieces}",
                                  style: TextStyles.font14Bold(
                                    context: navigateContext,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8.r),
                      child: IfTextBigThenSlide(
                        text: product.offerProduct.productName,
                        textStyle: TextStyles.font16Regular(
                          context: navigateContext,
                        ),
                        ifTextIsNotBig: TextPositionIfNotSliding.notCenter,
                      ),
                    ),
                    ConditionalBuilder(
                      condition:
                          (cartProduct.productSpecifies.isNotEmpty) ||
                          (cartProduct.productAdditions.isNotEmpty &&
                              cartProduct.productAdditions.containsKey(
                                "$index",
                              )),
                      builder: (_) => Padding(
                        padding: EdgeInsets.all(8.r),
                        child: ExpandablePanel(
                          theme: const ExpandableThemeData(
                            hasIcon: false,
                            useInkWell: false,
                          ),
                          header: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "more details",
                                style:
                                    TextStyles.font14Bold(
                                      context: navigateContext,
                                    ).copyWith(
                                      color: ColorManager.appMainColorReverse(
                                        context: navigateContext,
                                      ),
                                    ),
                              ),
                              SizedBox(width: 5.r),
                              Icon(
                                Icons.arrow_drop_down,
                                color: ColorManager.appMainColorReverse(
                                  context: navigateContext,
                                ),
                                size: 22.r,
                              ),
                            ],
                          ),
                          collapsed: const SizedBox.shrink(),
                          expanded: ConditionalBuilder(
                            condition: product.offerProductOfferPieces > 1,
                            builder: (_) => ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: product.offerProductOfferPieces
                                  .toInt(),
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: 10.r),
                              itemBuilder: (_, pieceIndex) => Card(
                                color: ColorManager.appMainColorReverse(
                                  context: navigateContext,
                                ),
                                margin: EdgeInsets.symmetric(vertical: 6.r),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(12.r),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "(${pieceIndex + 1})",
                                        style: TextStyles.font14Regular(
                                          context: navigateContext,
                                        ),
                                      ),
                                      SizedBox(height: 6.r),
                                      ConditionalBuilder(
                                        condition: cartProduct
                                            .productSpecifies
                                            .isNotEmpty,
                                        builder: (_) => Wrap(
                                          spacing: 6.r,
                                          runSpacing: 6.r,
                                          children: cartProduct.productSpecifies.entries.map((
                                            entry,
                                          ) {
                                            final option = entry.value.keys
                                                .toList()[0];
                                            final selectedOption =
                                                entry.value[option];
                                            return Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8.r,
                                                vertical: 8.r,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    ColorManager.appMainColorReverse(
                                                      context: navigateContext,
                                                    ),
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black12,
                                                    blurRadius: 6,
                                                    offset: Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              child: Text(
                                                "${entry.key} : $selectedOption",
                                                style: Theme.of(navigateContext)
                                                    .textTheme
                                                    .bodyMedium!
                                                    .copyWith(
                                                      color:
                                                          ColorManager.appMainColor(
                                                            context:
                                                                navigateContext,
                                                          ),
                                                    ),
                                                overflow: TextOverflow.visible,
                                                softWrap: true,
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                        fallback: (_) => SizedBox(),
                                      ),
                                      ConditionalBuilder(
                                        condition:
                                            cartProduct
                                                .productAdditions
                                                .isNotEmpty &&
                                            cartProduct.productAdditions
                                                .containsKey("$pieceIndex"),
                                        builder: (_) => Column(
                                          children: [
                                            SizedBox(height: 8.h),
                                            Text(
                                              "Additions",
                                              style: TextStyles.font14Regular(
                                                context: navigateContext,
                                              ),
                                            ),
                                            SizedBox(height: 4.h),
                                            Wrap(
                                              spacing: 6.r,
                                              runSpacing: 6.r,
                                              children: cartProduct
                                                  .productAdditions["$pieceIndex"]!
                                                  .entries
                                                  .map<Widget>((entry) {
                                                    return Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 8.r,
                                                            vertical: 8.r,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color:
                                                            ColorManager.appMainColorReverse(
                                                              context:
                                                                  navigateContext,
                                                            ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12.r,
                                                            ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color:
                                                                Colors.black12,
                                                            blurRadius: 6,
                                                            offset: Offset(
                                                              0,
                                                              3,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      child: Text(
                                                        "${entry.key} : ${entry.value}",
                                                        style: Theme.of(navigateContext)
                                                            .textTheme
                                                            .bodyMedium!
                                                            .copyWith(
                                                              color: ColorManager.appMainColor(
                                                                context:
                                                                    navigateContext,
                                                              ),
                                                            ),
                                                        overflow: TextOverflow
                                                            .visible,
                                                        softWrap: true,
                                                      ),
                                                    );
                                                  })
                                                  .toList(),
                                            ),
                                          ],
                                        ),
                                        fallback: (_) => SizedBox(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            fallback: (_) => Card(
                              color: ColorManager.appMainColorReverse(
                                context: navigateContext,
                              ),
                              margin: EdgeInsets.symmetric(vertical: 6.r),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(12.r),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ConditionalBuilder(
                                      condition: cartProduct
                                          .productSpecifies
                                          .isNotEmpty,
                                      builder: (_) => Wrap(
                                        spacing: 6.r,
                                        runSpacing: 6.r,
                                        children: cartProduct.productSpecifies.entries.map((
                                          entry,
                                        ) {
                                          final option = entry.value.keys
                                              .toList()[0];
                                          final selectedOption =
                                              entry.value[option];
                                          return Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 8.r,
                                              vertical: 8.r,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  ColorManager.appMainColorReverse(
                                                    context: navigateContext,
                                                  ),
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black12,
                                                  blurRadius: 6,
                                                  offset: Offset(0, 3),
                                                ),
                                              ],
                                            ),
                                            child: Text(
                                              "${entry.key} : $selectedOption",
                                              style: Theme.of(navigateContext)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .copyWith(
                                                    color:
                                                        ColorManager.appMainColor(
                                                          context:
                                                              navigateContext,
                                                        ),
                                                  ),
                                              overflow: TextOverflow.visible,
                                              softWrap: true,
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                      fallback: (_) => SizedBox(),
                                    ),
                                    ConditionalBuilder(
                                      condition:
                                          cartProduct
                                              .productAdditions
                                              .isNotEmpty &&
                                          cartProduct.productAdditions
                                              .containsKey("0"),
                                      builder: (_) => Column(
                                        children: [
                                          SizedBox(height: 8.h),
                                          Text(
                                            "Additions",
                                            style: TextStyles.font14Regular(
                                              context: navigateContext,
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Wrap(
                                            spacing: 6.r,
                                            runSpacing: 6.r,
                                            children: cartProduct
                                                .productAdditions["0"]!
                                                .entries
                                                .map<Widget>((entry) {
                                                  return Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 8.r,
                                                          vertical: 8.r,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          ColorManager.appMainColorReverse(
                                                            context:
                                                                navigateContext,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12.r,
                                                          ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Colors.black12,
                                                          blurRadius: 6,
                                                          offset: Offset(0, 3),
                                                        ),
                                                      ],
                                                    ),
                                                    child: Text(
                                                      "${entry.key} : ${entry.value}",
                                                      style: Theme.of(navigateContext)
                                                          .textTheme
                                                          .bodyMedium!
                                                          .copyWith(
                                                            color: ColorManager.appMainColor(
                                                              context:
                                                                  navigateContext,
                                                            ),
                                                          ),
                                                      overflow:
                                                          TextOverflow.visible,
                                                      softWrap: true,
                                                    ),
                                                  );
                                                })
                                                .toList(),
                                          ),
                                        ],
                                      ),
                                      fallback: (_) => SizedBox(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      fallback: (_) => SizedBox(),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
