import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';

import '../../../../../../../utils/contains_arabic.dart';
import '../../controller/select_offer_states.dart';

class OfferProductDetails extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  final int openedIndex;

  const OfferProductDetails({
    super.key,
    required this.offer,
    required this.openedIndex,
  });

  @override
  Widget build(BuildContext context) {
    final OfferProductWithRealProductsValues selectedProduct =
        offer.offerProducts[openedIndex];

    final specifics = selectedProduct.offerProduct.productSpecifies;
    final additions = selectedProduct.offerProduct.productAdditions;
    final offerProductPieces = selectedProduct.offerProductOfferPieces;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BlocSelector<SelectOfferCubit, SelectOfferStates, Map<String, int>>(
          selector: (SelectOfferStates state) =>
              state.offerProductPiecesCounter,
          builder:
              (
                BuildContext offerProductPiecesCounterBuilderContext,
                Map<String, int> offerProductPiecesCounter,
              ) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Piece (${offerProductPiecesCounter[selectedProduct.offerProduct.productName] == null ? 1 : offerProductPiecesCounter[selectedProduct.offerProduct.productName]! + 1} / $offerProductPieces)",
                      style: TextStyles.font20Bold(context: context),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.arrow_back_ios,
                            color:
                                (offerProductPiecesCounter[selectedProduct
                                            .offerProduct
                                            .productName] ??
                                        0) >
                                    0
                                ? ColorManager.appMainColorReverse(
                                    context: context,
                                  )
                                : Colors.grey,
                            size: 24.r,
                          ),
                          onPressed:
                              (offerProductPiecesCounter[selectedProduct
                                          .offerProduct
                                          .productName] ??
                                      0) >
                                  0
                              ? () =>
                                    SelectOfferCubit.get(
                                      offerProductPiecesCounterBuilderContext,
                                    ).previousPiece(
                                      offerProductName: selectedProduct
                                          .offerProduct
                                          .productName,
                                    )
                              : null,
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.arrow_forward_ios,
                            color:
                                (offerProductPiecesCounter[selectedProduct
                                            .offerProduct
                                            .productName] ??
                                        0) <
                                    offerProductPieces - 1
                                ? ColorManager.appMainColorReverse(
                                    context: context,
                                  )
                                : Colors.grey,
                            size: 24.r,
                          ),
                          onPressed:
                              (offerProductPiecesCounter[selectedProduct
                                          .offerProduct
                                          .productName] ??
                                      0) <
                                  offerProductPieces - 1
                              ? () =>
                                    SelectOfferCubit.get(
                                      offerProductPiecesCounterBuilderContext,
                                    ).nextPiece(
                                      offerProductName: selectedProduct
                                          .offerProduct
                                          .productName,
                                    )
                              : null,
                        ),
                      ],
                    ),
                  ],
                );
              },
        ),
        SizedBox(height: 8.r),
        BlocSelector<SelectOfferCubit, SelectOfferStates, CurrentTap>(
          selector: (SelectOfferStates state) => state.currentTap,
          builder:
              (BuildContext currentTapBuilderContext, CurrentTap currentTap) {
                return Row(
                  children: [
                    _TabButton(
                      text: "Specifies",
                      isSelected: currentTap == CurrentTap.specifies,
                      onTap: () => SelectOfferCubit.get(
                        currentTapBuilderContext,
                      ).changeCurrentTap(currentTap: CurrentTap.specifies),
                    ),
                    SizedBox(width: 12.r),
                    _TabButton(
                      text: "Additions",
                      isSelected: currentTap == CurrentTap.additions,
                      onTap: () => SelectOfferCubit.get(
                        currentTapBuilderContext,
                      ).changeCurrentTap(currentTap: CurrentTap.additions),
                    ),
                  ],
                );
              },
        ),
        SizedBox(height: 16.r),
        BlocSelector<SelectOfferCubit, SelectOfferStates, CurrentTap>(
          selector: (SelectOfferStates state) => state.currentTap,
          builder: (BuildContext currentTapBuilderContext, CurrentTap currentTap) {
            return ConditionalBuilder(
              condition: currentTap == CurrentTap.specifies,
              builder: (context) {
                return ConditionalBuilder(
                  condition: specifics.isEmpty,
                  builder: (_) => Center(
                    child: Text(
                      "No specifics available.",
                      style: TextStyles.font16Bold(context: context),
                    ),
                  ),
                  fallback: (_) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(specifics.length, (specifyIndex) {
                      String specifyKey = specifics.keys.elementAt(
                        specifyIndex,
                      );
                      List<dynamic> options = specifics[specifyKey]!;
                      bool containsArabicText = containsArabic(specifyKey);

                      return Column(
                        crossAxisAlignment: containsArabicText
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          Text(
                            "$specifyKey :",
                            style: TextStyles.font18Bold(context: context),
                          ),
                          SizedBox(height: 8.r),
                          Wrap(
                            spacing: 10.r,
                            runSpacing: 10.r,
                            children: List.generate(options.length, (
                              optionIndex,
                            ) {
                              return BlocSelector<
                                SelectOfferCubit,
                                SelectOfferStates,
                                OfferSpecifiesModel
                              >(
                                selector: (SelectOfferStates state) =>
                                    OfferSpecifiesModel(
                                      selectedSpecifies:
                                          state.selectedSpecifies,
                                      offerProductPiecesCounter:
                                          state
                                              .offerProductPiecesCounter[selectedProduct
                                              .offerProduct
                                              .productName] ??
                                          0,
                                      startLoading: state.startLoading,
                                    ),
                                builder:
                                    (
                                      BuildContext specifiesBuilderContext,
                                      OfferSpecifiesModel specifiesModel,
                                    ) {
                                      final option = options[optionIndex];
                                      bool isSelected = false;
                                      if (specifiesModel
                                              .selectedSpecifies
                                              .isNotEmpty &&
                                          specifiesModel.selectedSpecifies
                                              .containsKey(
                                                selectedProduct
                                                    .offerProduct
                                                    .productName,
                                              ) &&
                                          specifiesModel
                                              .selectedSpecifies[selectedProduct
                                                  .offerProduct
                                                  .productName]!
                                              .containsKey(specifyKey) &&
                                          specifiesModel
                                              .selectedSpecifies[selectedProduct
                                                  .offerProduct
                                                  .productName]![specifyKey]!
                                              .containsKey(
                                                "${specifiesModel.offerProductPiecesCounter}",
                                              )) {
                                        isSelected =
                                            specifiesModel
                                                .selectedSpecifies[selectedProduct
                                                .offerProduct
                                                .productName]![specifyKey]!["${specifiesModel.offerProductPiecesCounter}"] ==
                                            option;
                                      }

                                      return GestureDetector(
                                        onTap: specifiesModel.startLoading
                                            ? null
                                            : () {
                                                SelectOfferCubit.get(
                                                  specifiesBuilderContext,
                                                ).selectSpecificOption(
                                                  selectedOfferProduct:
                                                      selectedProduct,
                                                  productNumberOfPieces:
                                                      specifiesModel
                                                          .offerProductPiecesCounter,
                                                  specifyIndex: specifyIndex,
                                                  optionIndex: optionIndex,
                                                );
                                              },
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            vertical: 10.r,
                                            horizontal: 14.r,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? ColorManager.appMainColor(
                                                    context: context,
                                                  )
                                                : (ColorManager.appMainColorReverse(
                                                    context: context,
                                                  )),
                                            borderRadius: BorderRadius.circular(
                                              25.r,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.05,
                                                ),
                                                blurRadius: 6.r,
                                                offset: Offset(0, 3.r),
                                              ),
                                            ],
                                          ),
                                          child: Text(
                                            option,
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                  fontSize: 16.r,
                                                  color: isSelected
                                                      ? ColorManager.themeSameColor(
                                                          context: context,
                                                        )
                                                      : ColorManager.themeReverseColor(
                                                          context: context,
                                                        ),
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                          ),
                                        ),
                                      );
                                    },
                              );
                            }),
                          ),
                        ],
                      );
                    }),
                  ),
                );
              },
              fallback: (context) {
                return ConditionalBuilder(
                  condition: additions.isEmpty,
                  builder: (_) => Center(
                    child: Text(
                      "No additions available.",
                      style: TextStyles.font16Bold(context: context),
                    ),
                  ),
                  fallback: (_) => Wrap(
                    spacing: 12.r,
                    runSpacing: 12.r,
                    children: List.generate(additions.length, (additionIndex) {
                      return BlocSelector<
                        SelectOfferCubit,
                        SelectOfferStates,
                        OfferAdditionsModel
                      >(
                        selector: (SelectOfferStates state) =>
                            OfferAdditionsModel(
                              selectedAdditions: state.selectedAdditions,
                              offerProductPiecesCounter:
                                  state
                                      .offerProductPiecesCounter[selectedProduct
                                      .offerProduct
                                      .productName] ??
                                  0,
                              startLoading: state.startLoading,
                            ),
                        builder:
                            (
                              BuildContext additionsBuilderContext,
                              OfferAdditionsModel additionsModel,
                            ) {
                              final additionKey = additions.keys.elementAt(
                                additionIndex,
                              );
                              final additionPrice = additions[additionKey];

                              bool isSelected = false;
                              if (additionsModel.selectedAdditions.isNotEmpty &&
                                  additionsModel.selectedAdditions.containsKey(
                                    selectedProduct.offerProduct.productName,
                                  ) &&
                                  additionsModel
                                      .selectedAdditions[selectedProduct
                                          .offerProduct
                                          .productName]!
                                      .containsKey(
                                        "${additionsModel.offerProductPiecesCounter}",
                                      ) &&
                                  additionsModel
                                      .selectedAdditions[selectedProduct
                                          .offerProduct
                                          .productName]!["${additionsModel.offerProductPiecesCounter}"]!
                                      .containsKey(additionKey)) {
                                isSelected = true;
                              }

                              return GestureDetector(
                                onTap: additionsModel.startLoading
                                    ? null
                                    : () {
                                        SelectOfferCubit.get(
                                          additionsBuilderContext,
                                        ).selectOrDeselectAddition(
                                          selectedOfferProduct: selectedProduct,
                                          productNumberOfPieces: additionsModel
                                              .offerProductPiecesCounter,
                                          additionIndex: additionIndex,
                                          offer: offer,
                                        );
                                      },
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 300),
                                  padding: EdgeInsets.symmetric(
                                    vertical: 10.r,
                                    horizontal: 14.r,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? ColorManager.appMainColor(
                                            context: context,
                                          )
                                        : ColorManager.appMainColorReverse(
                                            context: context,
                                          ),
                                    borderRadius: BorderRadius.circular(25.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                        blurRadius: 6.r,
                                        offset: Offset(0, 3.r),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    "$additionKey\n${additionPrice}EGP",
                                    textAlign: TextAlign.center,
                                    style:
                                        TextStyles.font16Bold(
                                          context: context,
                                        ).copyWith(
                                          color: isSelected
                                              ? ColorManager.themeSameColor(
                                                  context: context,
                                                )
                                              : ColorManager.themeReverseColor(
                                                  context: context,
                                                ),
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                  ),
                                ),
                              );
                            },
                      );
                    }),
                  ),
                );
              },
            );
          },
        ),
        SizedBox(height: 16.r),
      ],
    );
  }
}

class OfferSpecifiesModel extends Equatable {
  final Map<String, Map<String, Map<String, String>>> selectedSpecifies;
  final int offerProductPiecesCounter;
  final bool startLoading;

  const OfferSpecifiesModel({
    required this.selectedSpecifies,
    required this.offerProductPiecesCounter,
    required this.startLoading,
  });

  @override
  List<Object?> get props => [
    selectedSpecifies,
    offerProductPiecesCounter,
    startLoading,
  ];
}

class OfferAdditionsModel extends Equatable {
  final Map<String, Map<String, Map<String, double>>> selectedAdditions;
  final int offerProductPiecesCounter;
  final bool startLoading;

  const OfferAdditionsModel({
    required this.selectedAdditions,
    required this.offerProductPiecesCounter,
    required this.startLoading,
  });

  @override
  List<Object?> get props => [
    selectedAdditions,
    offerProductPiecesCounter,
    startLoading,
  ];
}

class _TabButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 8.r),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorManager.appMainColorReverse(context: context)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? ColorManager.appMainColorReverse(context: context)
                : Colors.grey,
          ),
        ),
        child: Text(
          text,
          style: TextStyles.font16Bold(context: context).copyWith(
            color: isSelected
                ? ColorManager.themeSameColor(context: context)
                : ColorManager.themeReverseColor(context: context),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
