import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/shared/utils/text_styles.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/app_cubit/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/app_states.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/utils/constants.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';

import '../../../../../../../shared/utils/color_manager.dart';
import '../../../../../../../shared/app_constants.dart';
import '../../../../../../../shared/utils/contains_arabic.dart';
import '../../../domain/entities/offer_entities/offer_address_headers_entity.dart';
import '../../../domain/entities/offer_entities/product_address_headers_entity.dart';
import '../../../../../router/routes.dart';

class OfferBuilder extends StatelessWidget {
  static double offerWidth = 176.w;
  static double theOldPrice = 0;

  final OfferWithRealProductsValues offer;
  final bool isUserScreen;

  const OfferBuilder({
    super.key,
    required this.offer,
    required this.isUserScreen,
  });

  @override
  Widget build(BuildContext navigationContext) {
    AppCubit? cubit;
    if (isUserScreen) {
      cubit = navigationContext.read<AppCubit>();
    }

    for (OfferProductWithRealProductsValues offerProduct
        in offer.offerProducts) {
      theOldPrice +=
          (offerProduct.offerProduct.productPrice +
          offerProduct.offerProductOfferPieces);
    }

    return GestureDetector(
      onTap: () {
        if (isUserScreen) {
          cubit!.selectedOffer(pageContext: navigationContext, offer: offer);
        }
      },
      child: Container(
        width: offerWidth,
        decoration: BoxDecoration(
          color: ColorManager.backgroundColor(context: navigationContext),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: ColorManager.themeReverseColor(
                context: navigationContext,
              ).withOpacity(.1),
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ConditionalBuilder(
                    condition: offer.offerProducts.length == 1,
                    builder: (_) => Column(
                      children: [
                        Expanded(
                          child: CachedNetworkImage(
                            imageUrl: offer
                                .offerProducts[0]
                                .offerProduct
                                .productImages![0],
                            fit: BoxFit.cover,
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
                                  context: navigationContext,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    fallback: (_) => ConditionalBuilder(
                      condition: offer.offerProducts.length == 2,
                      builder: (_) => Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Expanded(
                                  child: CachedNetworkImage(
                                    imageUrl: offer
                                        .offerProducts[0]
                                        .offerProduct
                                        .productImages![0],
                                    fit: BoxFit.cover,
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
                                          context: navigationContext,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(width: 2, color: Colors.black),
                          Expanded(
                            child: Column(
                              children: [
                                Expanded(
                                  child: CachedNetworkImage(
                                    imageUrl: offer
                                        .offerProducts[1]
                                        .offerProduct
                                        .productImages![0],
                                    fit: BoxFit.cover,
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
                                          context: navigationContext,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      fallback: (_) => ConditionalBuilder(
                        condition: offer.offerProducts.length == 3,
                        builder: (_) => Column(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: CachedNetworkImage(
                                            imageUrl: offer
                                                .offerProducts[0]
                                                .offerProduct
                                                .productImages![0],
                                            fit: BoxFit.cover,
                                            placeholder: (_, url) => Center(
                                              child: Platform.isIOS
                                                  ? CupertinoActivityIndicator()
                                                  : CircularProgressIndicator(),
                                            ),
                                            errorWidget: (_, url, error) =>
                                                Center(
                                                  child: Icon(
                                                    Icons.broken_image,
                                                    size: 25.r,
                                                    color: ColorManager.grey(
                                                      context:
                                                          navigationContext,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(width: 2, color: Colors.black),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: CachedNetworkImage(
                                            imageUrl: offer
                                                .offerProducts[1]
                                                .offerProduct
                                                .productImages![0],
                                            fit: BoxFit.cover,
                                            placeholder: (_, url) => Center(
                                              child: Platform.isIOS
                                                  ? CupertinoActivityIndicator()
                                                  : CircularProgressIndicator(),
                                            ),
                                            errorWidget: (_, url, error) =>
                                                Center(
                                                  child: Icon(
                                                    Icons.broken_image,
                                                    size: 25.r,
                                                    color: ColorManager.grey(
                                                      context:
                                                          navigationContext,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(height: 2, color: Colors.black),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: CachedNetworkImage(
                                            imageUrl: offer
                                                .offerProducts[2]
                                                .offerProduct
                                                .productImages![0],
                                            fit: BoxFit.cover,
                                            placeholder: (_, url) => Center(
                                              child: Platform.isIOS
                                                  ? CupertinoActivityIndicator()
                                                  : CircularProgressIndicator(),
                                            ),
                                            errorWidget: (_, url, error) =>
                                                Center(
                                                  child: Icon(
                                                    Icons.broken_image,
                                                    size: 25.r,
                                                    color: ColorManager.grey(
                                                      context:
                                                          navigationContext,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(width: 2, color: Colors.black),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: Container(color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        fallback: (_) => ConditionalBuilder(
                          condition: offer.offerProducts.length == 4,
                          builder: (_) => Column(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: CachedNetworkImage(
                                              imageUrl: offer
                                                  .offerProducts[0]
                                                  .offerProduct
                                                  .productImages![0],
                                              fit: BoxFit.cover,
                                              placeholder: (_, url) => Center(
                                                child: Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ),
                                              errorWidget: (_, url, error) =>
                                                  Center(
                                                    child: Icon(
                                                      Icons.broken_image,
                                                      size: 25.r,
                                                      color: ColorManager.grey(
                                                        context:
                                                            navigationContext,
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(width: 2, color: Colors.black),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: CachedNetworkImage(
                                              imageUrl: offer
                                                  .offerProducts[1]
                                                  .offerProduct
                                                  .productImages![0],
                                              fit: BoxFit.cover,
                                              placeholder: (_, url) => Center(
                                                child: Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ),
                                              errorWidget: (_, url, error) =>
                                                  Center(
                                                    child: Icon(
                                                      Icons.broken_image,
                                                      size: 25.r,
                                                      color: ColorManager.grey(
                                                        context:
                                                            navigationContext,
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(height: 2, color: Colors.black),
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: CachedNetworkImage(
                                              imageUrl: offer
                                                  .offerProducts[2]
                                                  .offerProduct
                                                  .productImages![0],
                                              fit: BoxFit.cover,
                                              placeholder: (_, url) => Center(
                                                child: Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ),
                                              errorWidget: (_, url, error) =>
                                                  Center(
                                                    child: Icon(
                                                      Icons.broken_image,
                                                      size: 25.r,
                                                      color: ColorManager.grey(
                                                        context:
                                                            navigationContext,
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(width: 2, color: Colors.black),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: CachedNetworkImage(
                                              imageUrl: offer
                                                  .offerProducts[3]
                                                  .offerProduct
                                                  .productImages![0],
                                              fit: BoxFit.cover,
                                              placeholder: (_, url) => Center(
                                                child: Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ),
                                              errorWidget: (_, url, error) =>
                                                  Center(
                                                    child: Icon(
                                                      Icons.broken_image,
                                                      size: 25.r,
                                                      color: ColorManager.grey(
                                                        context:
                                                            navigationContext,
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          fallback: (_) => Column(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: CachedNetworkImage(
                                              imageUrl: offer
                                                  .offerProducts[0]
                                                  .offerProduct
                                                  .productImages![0],
                                              fit: BoxFit.cover,
                                              placeholder: (_, url) => Center(
                                                child: Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ),
                                              errorWidget: (_, url, error) =>
                                                  Center(
                                                    child: Icon(
                                                      Icons.broken_image,
                                                      size: 25.r,
                                                      color: ColorManager.grey(
                                                        context:
                                                            navigationContext,
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(width: 2, color: Colors.black),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: CachedNetworkImage(
                                              imageUrl: offer
                                                  .offerProducts[1]
                                                  .offerProduct
                                                  .productImages![0],
                                              fit: BoxFit.cover,
                                              placeholder: (_, url) => Center(
                                                child: Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ),
                                              errorWidget: (_, url, error) =>
                                                  Center(
                                                    child: Icon(
                                                      Icons.broken_image,
                                                      size: 25.r,
                                                      color: ColorManager.grey(
                                                        context:
                                                            navigationContext,
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(height: 2, color: Colors.black),
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: CachedNetworkImage(
                                              imageUrl: offer
                                                  .offerProducts[2]
                                                  .offerProduct
                                                  .productImages![0],
                                              fit: BoxFit.cover,
                                              placeholder: (_, url) => Center(
                                                child: Platform.isIOS
                                                    ? CupertinoActivityIndicator()
                                                    : CircularProgressIndicator(),
                                              ),
                                              errorWidget: (_, url, error) =>
                                                  Center(
                                                    child: Icon(
                                                      Icons.broken_image,
                                                      size: 25.r,
                                                      color: ColorManager.grey(
                                                        context:
                                                            navigationContext,
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(width: 2, color: Colors.black),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                CachedNetworkImage(
                                                  imageUrl: offer
                                                      .offerProducts[3]
                                                      .offerProduct
                                                      .productImages![0],
                                                  fit: BoxFit.cover,
                                                  placeholder: (_, url) => Center(
                                                    child: Platform.isIOS
                                                        ? CupertinoActivityIndicator()
                                                        : CircularProgressIndicator(),
                                                  ),
                                                  errorWidget:
                                                      (_, url, error) => Center(
                                                        child: Icon(
                                                          Icons.broken_image,
                                                          size: 25.r,
                                                          color: ColorManager.grey(
                                                            context:
                                                                navigationContext,
                                                          ),
                                                        ),
                                                      ),
                                                ),
                                                Container(
                                                  color: Colors.black54,
                                                  child: Center(
                                                    child: Text(
                                                      "+${offer.offerProducts.length - 4}",
                                                      style:
                                                          TextStyles.font15Regular(
                                                            context:
                                                                navigationContext,
                                                          ).copyWith(
                                                            color: Colors.white,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (isUserScreen)
                  Positioned(
                    top: 6.r,
                    right: 6.r,
                    child: BlocSelector<AppCubit, AppStates, bool>(
                      selector: (state) => state.likes.any((item) {
                        if (item is ProductAddressHeadersEntity) {
                          return item.productId == offer.offerId;
                        } else if (item is OfferAddressHeadersEntity) {
                          return item.offerId == offer.offerId;
                        }
                        return false;
                      }),
                      builder: (_, isLiked) {
                        return GestureDetector(
                          onTap: () {
                            if (Constants.user == null) {
                              navigationContext.push(
                                Routes.registerScreen,
                                extra: true,
                              );
                              return;
                            }
                            if (isLiked) {
                              cubit!.unlike(item: offer);
                            } else {
                              cubit!.like(item: offer);
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.all(4.r),
                            decoration: BoxDecoration(
                              color: isLiked ? Colors.red : Colors.black45,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isLiked ? Icons.favorite : Icons.favorite_outline,
                              color: Colors.white,
                              size: 20.r,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.r,
                      vertical: 2.r,
                    ),
                    color: Colors.yellowAccent,
                    child: Text(
                      "${((theOldPrice - offer.offerNewPrice) / theOldPrice * 100).toStringAsFixed(0)}%",
                      style: TextStyles.font14Bold(
                        context: navigationContext,
                      ).copyWith(color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(8.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  IfTextBigThenSlide(
                    text: offer.offerName,
                    textStyle: TextStyles.font16Bold(
                      context: navigationContext,
                    ),
                    ifTextIsNotBig: TextPositionIfNotSliding.notCenter,
                  ),
                  SizedBox(height: 4.r),
                  Row(
                    mainAxisAlignment:
                        containsArabic(
                          offer.offerDescription ?? "No Description",
                        )
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          offer.offerDescription ?? "No Description",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection:
                              containsArabic(
                                offer.offerDescription ?? "No Description",
                              )
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style:
                              TextStyles.font12Regular(
                                context: navigationContext,
                              ).copyWith(
                                color: ColorManager.grey(
                                  context: navigationContext,
                                ),
                              ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.r),
                  ConditionalBuilder(
                    condition:
                        AppConstants.offerDateInlineCondition(
                              theOffer: offer,
                            ) ==
                            AppConstants.expiredText ||
                        AppConstants.offerDateInlineCondition(
                              theOffer: offer,
                            ) ==
                            AppConstants.untilStocksLastText,
                    builder: (_) => Text(
                      AppConstants.offerDateInlineCondition(theOffer: offer),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.font16Bold(context: navigationContext)
                          .copyWith(
                            color:
                                AppConstants.offerDateInlineCondition(
                                      theOffer: offer,
                                    ) ==
                                    AppConstants.expiredText
                                ? ColorManager.grey(context: navigationContext)
                                : ColorManager.themeReverseColor(
                                    context: navigationContext,
                                  ),
                          ),
                    ),
                    fallback: (_) => StreamBuilder<int>(
                      stream: Stream.periodic(
                        const Duration(seconds: 1),
                        (count) => count,
                      ),
                      builder: (context, snapshot) {
                        return Text(
                          AppConstants.offerDateInlineCondition(
                            theOffer: offer,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyles.font16Bold(
                                context: navigationContext,
                              ).copyWith(
                                color:
                                    AppConstants.offerDateInlineCondition(
                                          theOffer: offer,
                                        ) ==
                                        AppConstants.expiredText
                                    ? ColorManager.grey(
                                        context: navigationContext,
                                      )
                                    : ColorManager.themeReverseColor(
                                        context: navigationContext,
                                      ),
                              ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: (14.r * 5),
                    child: Row(
                      children: [
                        ...List.generate(
                          offer.offerFullStars.toInt(),
                          (_) =>
                              Icon(Icons.star, color: Colors.amber, size: 14.r),
                        ),
                        ...List.generate(
                          offer.offerHalfStars.toInt(),
                          (_) => Icon(
                            Icons.star_half,
                            color: Colors.amber,
                            size: 14.r,
                          ),
                        ),
                        ...List.generate(
                          offer.offerEmptyStars.toInt(),
                          (_) => Icon(
                            Icons.star_border,
                            color: Colors.amber,
                            size: 14.r,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                theOldPrice.toStringAsFixed(1),
                                style:
                                    TextStyles.font12Bold(
                                      context: navigationContext,
                                    ).copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: Colors.red,
                                      decorationThickness: 2.5,
                                      color: ColorManager.grey(
                                        context: navigationContext,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                offer.offerNewPrice.toStringAsFixed(1),
                                style: TextStyles.font14Bold(
                                  context: navigationContext,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Text(
                        "EGP",
                        style: TextStyles.font40ExtraLight(
                          context: navigationContext,
                        ).copyWith(height: .8),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
