import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/contains_arabic.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ProductSpecifies extends StatelessWidget {
  final ProductWithRealValues product;
  const ProductSpecifies({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (product.productEntity.productSpecifies.isNotEmpty)
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final specificsKeys = product.productEntity.productSpecifies.keys
                  .toList();
              final key = specificsKeys[index];
              final options = product.productEntity.productSpecifies[key]!;

              return Column(
                crossAxisAlignment: containsArabic(key)
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    "$key :",
                    style: TextStyles.font18SemiBold(context: context),
                  ),
                  SizedBox(height: 8.r),
                  Wrap(
                    spacing: 10.r,
                    runSpacing: 10.r,
                    children: List.generate(options.length, (index2) {
                      return BlocSelector<
                        SelectProductCubit,
                        SelectProductStates,
                        ({
                          Map<String, int> selectedSpecifies,
                          bool startLoading,
                        })
                      >(
                        selector: (SelectProductStates state) => (
                          selectedSpecifies: state.selectedSpecifies,
                          startLoading: state.startLoading,
                        ),
                        builder:
                            (
                              BuildContext specifiesBuilderContext,
                              ({
                                Map<String, int> selectedSpecifies,
                                bool startLoading,
                              })
                              specifiesModel,
                            ) {
                              final bool isSelected =
                                  specifiesModel.selectedSpecifies[key] ==
                                  index2;
                              return GestureDetector(
                                onTap: specifiesModel.startLoading
                                    ? null
                                    : () => SelectProductCubit.get(context)
                                          .selectSpecifyOption(
                                            specify: key,
                                            optionIndex: index2,
                                          ),
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 250),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.r,
                                    vertical: 10.r,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? ColorManager.appMainColor(
                                            context: context,
                                          )
                                        : ColorManager.appMainColorReverse(
                                            context: context,
                                          ),
                                    borderRadius: BorderRadius.circular(30.r),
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
                                    options[index2],
                                    style:
                                        TextStyles.font16Regular(
                                          context: context,
                                        ).copyWith(
                                          color: isSelected
                                              ? ColorManager.themeSameColor(
                                                  context:
                                                      context,
                                                )
                                              : ColorManager.themeReverseColor(
                                                  context:
                                                      context,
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
            },
            separatorBuilder: (_, __) => SizedBox(height: 16),
            itemCount: product.productEntity.productSpecifies.keys.length,
          ),
        if (product.productEntity.productSpecifies.isNotEmpty)
          SizedBox(height: 8.r),
      ],
    );
  }
}
