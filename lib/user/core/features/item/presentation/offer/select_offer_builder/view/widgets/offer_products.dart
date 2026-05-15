import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_specifies_and_additions.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

/// selectedSpecifies model example :
// selectedSpecifies = {
//   "productOneName" : {
//     "specify1" : {
//       offerPiece1 : "option",
//       offerPiece2 : "option",
//     },
//     "specify1" : {
//       offerPiece1 : "option",
//       offerPiece2 : "option",
//     }
//   },
//   "productTwoName" : {
//     "specify1" : {
//       offerPiece1 : "option",
//       offerPiece2 : "option",
//     },
//     "specify1" : {
//       offerPiece1 : "option",
//       offerPiece2 : "option",
//     }
//   }
// }
//

/// selectedAdditions model example :
// selectedAdditions = {
//   'product1' :{
//     '0' : {
//       "addition1" : 10,
//     },
//   },
//   'product2' :{
//     '0' : {
//       "addition1" : 2,
//       "addition2" : 50,
//     },
//   }
// };

class OfferProducts extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  const OfferProducts({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OfferProductsAndTheirLengthText(
          offerProductsLength: offer.offerProducts.length,
        ),
        OfferProductWhichIfTapedThenShowOfferProductSpecifiesAndAdditionsToSelect(
          offerProducts: offer.offerProducts,
        ),
        Padding(
          padding: EdgeInsets.all(8.0.r),
          child: BlocSelector<SelectOfferCubit, SelectOfferStates, int?>(
            selector: (SelectOfferStates state) =>
                state.openedSpecificsAndAdditions,
            builder: (context, openedIndex) {
              if (openedIndex == null) {
                return SizedBox.shrink();
              }
              return OfferProductDetails(
                offer: offer,
                openedIndex: openedIndex,
              );
            },
          ),
        ),
      ],
    );
  }
}

class OfferProductsAndTheirLengthText extends StatelessWidget {
  final int offerProductsLength;
  const OfferProductsAndTheirLengthText({
    super.key,
    required this.offerProductsLength,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 8.0.h),
      child: Text(
        "Offer products ($offerProductsLength) : ",
        style: TextStyles.font20Regular(
          context: context,
        ).copyWith(color: ColorManager.themeReverseColor(context: context)),
      ),
    );
  }
}

class OfferProductWhichIfTapedThenShowOfferProductSpecifiesAndAdditionsToSelect
    extends StatelessWidget {
  final List<OfferProductWithRealProductsValues> offerProducts;
  const OfferProductWhichIfTapedThenShowOfferProductSpecifiesAndAdditionsToSelect({
    super.key,
    required this.offerProducts,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.r + 16.r,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: offerProducts.length,
        separatorBuilder: (_, __) => SizedBox(width: 12.r),
        itemBuilder: (_, index) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 40.r,
                child:
                    BlocSelector<
                      SelectOfferCubit,
                      SelectOfferStates,
                      ({
                        int? opedSpecificsAndAdditions,
                        bool startLoading,
                        bool isCheckedProductsContainsProductName,
                      })
                    >(
                      selector: (state) => (
                        opedSpecificsAndAdditions:
                            state.openedSpecificsAndAdditions,
                        startLoading: state.startLoading,
                        isCheckedProductsContainsProductName: state
                            .checkedProducts
                            .contains(
                              offerProducts[index].offerProduct.productName,
                            ),
                      ),
                      builder:
                          (
                            context,
                            ({
                              int? opedSpecificsAndAdditions,
                              bool startLoading,
                              bool isCheckedProductsContainsProductName,
                            })
                            offerProductsModel,
                          ) {
                            final bool isProductHasNoSpecifiesOrAdditions =
                                offerProducts[index]
                                    .offerProduct
                                    .productSpecifies
                                    .isEmpty &&
                                offerProducts[index]
                                    .offerProduct
                                    .productAdditions
                                    .isEmpty;
                            final bool isProductOpen =
                                offerProductsModel.opedSpecificsAndAdditions ==
                                index;

                            return GestureDetector(
                              onTap:
                                  offerProductsModel.startLoading ||
                                      isProductHasNoSpecifiesOrAdditions
                                  ? null
                                  : () {
                                      SelectOfferCubit.get(
                                        context,
                                      ).handleOpedSpecificsAndAdditions(index);
                                    },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.r,
                                  vertical: 8.r,
                                ),
                                decoration: BoxDecoration(
                                  color: isProductOpen
                                      ? ColorManager.appMainColor(
                                          context: context,
                                        )
                                      : (ColorManager.appMainColorReverse(
                                          context: context,
                                        )),
                                  borderRadius: BorderRadius.circular(12.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.15,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      "${offerProducts[index].offerProductOfferPieces}x ${offerProducts[index].offerProduct.productName}",
                                      style:
                                          TextStyles.font16SemiBold(
                                            context: context,
                                          ).copyWith(
                                            color: isProductOpen
                                                ? ColorManager.themeSameColor(
                                                    context: context,
                                                  )
                                                : ColorManager.themeReverseColor(
                                                    context: context,
                                                  ),
                                          ),
                                    ),
                                    if (offerProductsModel
                                        .isCheckedProductsContainsProductName)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 6.0,
                                        ),
                                        child: Icon(
                                          Icons.verified_rounded,
                                          size: 18.r,
                                          color: isProductOpen
                                              ? ColorManager.themeSameColor(
                                                  context: context,
                                                )
                                              : ColorManager.themeReverseColor(
                                                  context: context,
                                                ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                    ),
              ),
            ],
          );
        },
      ),
    );
  }
}