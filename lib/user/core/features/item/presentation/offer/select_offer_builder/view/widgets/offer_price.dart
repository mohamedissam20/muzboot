import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class OfferPrice extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  const OfferPrice({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    // final SelectOfferCubit cubit = context.read<SelectOfferCubit>();
    // final double theOldPrice = cubit.getOfferOldPrice(offer: offer);
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: ColorManager.appMainColorReverse(context: context),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocSelector<SelectOfferCubit, SelectOfferStates, num>(
                selector: (state) => state.oldPrice,
                builder: (BuildContext con, oldPrice) => Text(
                  "${oldPrice.toStringAsFixed(1)} EGP",
                  style: TextStyles.font14SemiBold(context: context).copyWith(
                    color: ColorManager.oldPriceColor(context: context),
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Colors.red,
                    decorationThickness: 2,
                  ),
                ),
              ),
              BlocSelector<SelectOfferCubit, SelectOfferStates, num>(
                selector: (state) => state.newPrice,
                builder: (BuildContext con, newPrice) => Text(
                  "${newPrice.toStringAsFixed(1)} EGP",
                  style: Theme.of(con).textTheme.bodyMedium!.copyWith(
                    fontSize: 20.r,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          BlocSelector<SelectOfferCubit, SelectOfferStates, (num, num)>(
            selector: (state) => (state.oldPrice, state.newPrice),
            builder: (BuildContext con, (num oldPrice, num newPrice) tuple) {
              final oldPrice = tuple.$1;
              final newPrice = tuple.$2;
              return Container(
                padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  "-${((oldPrice - newPrice) / oldPrice * 100).toStringAsFixed(1)}%",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.r,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
