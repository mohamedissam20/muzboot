import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/category_products_builder.dart';

import 'brand_offers_list_and_load_more_button.dart';

class CategoriesItemsAndOffersList extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const CategoriesItemsAndOffersList({
    super.key,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 11.w, end: 11.w, bottom: 8.r),
      child: BlocSelector<BrandItemsCubit, BrandItemsStates, String>(
        selector: (BrandItemsStates state) => state.selectedCategory!,
        builder:
            (
              BuildContext listsAndLoadMoreButtonBuilderContext,
              String selectedCategory,
            ) {
              return ConditionalBuilder(
                condition: selectedCategory != cubit.offersString,
                builder: (_) => CategoryProductsBuilder(
                  itemsScreenParametersEntity: itemsScreenParametersEntity,
                ),
                fallback: (_) => BrandOffersListAndLoadMoreButton(
                  itemsScreenParametersEntity: itemsScreenParametersEntity,
                ),
              );
            },
      ),
    );
  }
}
