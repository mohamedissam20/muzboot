import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class OfferCounterBuilder extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  const OfferCounterBuilder({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final SelectOfferCubit cubit = SelectOfferCubit.get(context);
    return BlocSelector<
      SelectOfferCubit,
      SelectOfferStates,
      ({int counter, bool startLoading})
    >(
      selector: (state) =>
          (counter: state.counter, startLoading: state.startLoading),
      builder: (context, ({int counter, bool startLoading}) counterModel) {
        bool canDecrease =
            counterModel.counter > 1 && !counterModel.startLoading;
        bool canIncrease =
            (offer.offerMaxPieces! == 0 ||
                counterModel.counter < offer.offerMaxPieces!) &&
            !counterModel.startLoading;

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 8.r),
          decoration: BoxDecoration(
            color: ColorManager.appMainColor(context: context),
            borderRadius: BorderRadius.circular(30.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 6.r,
                offset: Offset(0, 3.r),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: canDecrease ? () => cubit.decreaseCounter(offer) : null,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: canDecrease
                        ? ColorManager.appMainColorReverse(context: context)
                        : ColorManager.grey(context: context),
                  ),
                  child: Icon(
                    Icons.remove,
                    color: canDecrease
                        ? ColorManager.themeSameColor(context: context)
                        : ColorManager.themeReverseColor(context: context),
                    size: 22.r,
                  ),
                ),
              ),
              SizedBox(width: 10.r),
              Text(
                '${counterModel.counter}',
                style: TextStyles.font22SemiBold(context: context),
              ),
              SizedBox(width: 10.r),
              GestureDetector(
                onTap: canIncrease ? () => cubit.increaseCounter(offer) : null,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: canIncrease
                        ? ColorManager.appMainColorReverse(context: context)
                        : ColorManager.grey(context: context),
                  ),
                  child: Icon(
                    Icons.add,
                    color: canIncrease
                        ? ColorManager.themeSameColor(context: context)
                        : ColorManager.themeReverseColor(context: context),
                    size: 22.r,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
