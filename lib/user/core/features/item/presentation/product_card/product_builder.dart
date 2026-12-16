import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/controller/app_states.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/features/item/presentation/product_details/view/product_bottom_sheet.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/core/utils/contains_arabic.dart';

class ProductBuilder extends StatelessWidget with ProductBottomSheetMixin {
  static double productWidth = 176.w;

  final ProductEntity product;
  final bool isUserScreen;

  const ProductBuilder({
    super.key,
    required this.product,
    required this.isUserScreen,
  });

  @override
  Widget build(BuildContext navigationContext) {
    AppCubit? cubit;
    if (isUserScreen) {
      cubit = navigationContext.read<AppCubit>();
    }

    return GestureDetector(
      onTap: () {
        selectProduct(pageContext: navigationContext, product: product);
      },
      child: Container(
        width: productWidth,
        decoration: BoxDecoration(
          color: ColorManager.backgroundColor(context: navigationContext),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: ColorManager.themeReverseColor(context: navigationContext)
                  .withValues(alpha: .1),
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
                  child: CachedNetworkImage(
                    imageUrl: product.productImages[0],
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Center(
                      child: Platform.isIOS
                          ? CupertinoActivityIndicator()
                          : CircularProgressIndicator(),
                    ),
                    errorWidget: (context, url, error) => Center(
                      child: Icon(
                        Icons.broken_image,
                        size: 28.r,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
                if (isUserScreen)
                  Positioned(
                    top: 6.r,
                    right: 6.r,
                    child: BlocSelector<AppCubit, AppStates, bool>(
                      selector: (AppStates state) => state.likes.any((item) {
                        return item.productId == product.productId;
                      }),
                      builder: (_, isLiked) {
                        return GestureDetector(
                          onTap: () {
                            if (AppConstants.user == null) {
                              navigationContext.push(
                                AuthenticationRoutePaths.registerScreen,
                                extra: true,
                              );
                              return;
                            }
                            if (isLiked) {
                              cubit!.unlike(item: product);
                            } else {
                              cubit!.like(item: product);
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
              ],
            ),
            Padding(
              padding: EdgeInsets.all(8.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IfTextBigThenSlide(
                    text: product.productName,
                    textStyle: TextStyles.font16Bold(
                      context: navigationContext,
                    ),
                    ifTextIsNotBig: TextPositionIfNotSliding.notCenter,
                  ),
                  SizedBox(height: 4.r),
                  Row(
                    mainAxisAlignment:
                        containsArabic(
                          product.productDescription ?? "No Description",
                        )
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.productDescription ?? "No Description",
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
                      ),
                    ],
                  ),
                  SizedBox(height: 6.r),
                  Row(
                    children: [
                      ...List.generate(
                        product.productFullStars.toInt(),
                        (_) =>
                            Icon(Icons.star, color: Colors.amber, size: 14.r),
                      ),
                      ...List.generate(
                        product.productHalfStars.toInt(),
                        (_) => Icon(
                          Icons.star_half,
                          color: Colors.amber,
                          size: 14.r,
                        ),
                      ),
                      ...List.generate(
                        product.productEmptyStars.toInt(),
                        (_) => Icon(
                          Icons.star_border,
                          color: Colors.amber,
                          size: 14.r,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.r),
                  Text(
                    "${product.productPrice} EGP",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.r,
                    ),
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
