import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/category_products_builder.dart';

class CategoriesProductsList extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const CategoriesProductsList({
    super.key,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 11.w, end: 11.w),
      child: BlocSelector<BrandItemsCubit, BrandItemsStates, String>(
        selector: (BrandItemsStates state) => state.selectedCategory!,
        builder:
            (
              BuildContext listsAndLoadMoreButtonBuilderContext,
              String selectedCategory,
            ) {
              return CategoryProductsBuilder(
                itemsScreenParametersEntity: itemsScreenParametersEntity,
              );
            },
      ),
    );
  }
}
