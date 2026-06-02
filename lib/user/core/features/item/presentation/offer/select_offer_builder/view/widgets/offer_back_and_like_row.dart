import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/controller/app_states.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';

class OfferBackAndLikeRow extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  final BuildContext bottomSheetBuilderContext;
  const OfferBackAndLikeRow({
    super.key,
    required this.offer,
    required this.bottomSheetBuilderContext,
  });

  @override
  Widget build(_) {
    return Row(
      children: [
        Padding(
          padding: EdgeInsets.all(8.0.r),
          child: GestureDetector(
            onTap: () {
              Navigator.pop(bottomSheetBuilderContext);
            },
            child: Container(
              height: 30.r,
              width: 30.r,
              decoration: BoxDecoration(
                color: ColorManager.themeReverseColor(
                  context: bottomSheetBuilderContext,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4.r,
                    offset: Offset(0, 2.r),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back,
                color: ColorManager.themeSameColor(
                  context: bottomSheetBuilderContext,
                ),
                size: 20.r,
              ),
            ),
          ),
        ),
        Spacer(),
        Padding(
          padding: EdgeInsets.all(8.0.r),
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
                  if (AppConstants.user == null) {
                    bottomSheetBuilderContext.trackedPush(
                      Routes.registerScreen,
                      extra: true,
                    );
                    return;
                  }
                  if (isLiked) {
                    AppConstants.appCubit.unlike(item: offer);
                  } else {
                    AppConstants.appCubit.like(item: offer);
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
    );
  }
}
