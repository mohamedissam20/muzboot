import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/category_products_failure.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/category_products_list_and_load_more_button.dart';

class CategoryProductsBuilder extends StatelessWidget {
  const CategoryProductsBuilder({super.key});

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();

    return BlocSelector<BrandItemsCubit, BrandItemsStates, String>(
      selector: (BrandItemsStates state) => state.selectedCategory!,
      builder: (_, selectedCategory) {
        final Either<Failure, ProductListAndLoadMoreEntity>
        categoryItemsListAndButtonStatusEither =
            cubit.categoriesProducts[selectedCategory]!;
        return ConditionalBuilder(
          condition: categoryItemsListAndButtonStatusEither.isLeft(),
          builder: (_) => const CategoryProductsFailure(),
          fallback: (_) {
            final List<ProductWithRealValues> productList =
                categoryItemsListAndButtonStatusEither
                    .getOrElse(() => throw Exception())
                    .products;
            return ConditionalBuilder(
              condition: productList.isNotEmpty,
              builder: (_) => CategoryProductsListAndLoadMoreButton(
                categoryId: selectedCategory,
              ),
              fallback: (_) => SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.6,
                child: Center(
                  child: Text(
                    "no products in ${cubit.categories.firstWhere((element) => element.categoryId == selectedCategory).categoryName}",
                    style: TextStyles.font24Regular(context: context),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
