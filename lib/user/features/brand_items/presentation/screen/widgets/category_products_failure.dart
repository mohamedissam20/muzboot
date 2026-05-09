import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brand_items/domain/entities/product_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/message_builder.dart';

class CategoryProductsFailure extends StatelessWidget {
  const CategoryProductsFailure({super.key});

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return BlocSelector<BrandItemsCubit, BrandItemsStates, String>(
      selector: (BrandItemsStates state) => state.selectedCategory!,
      builder: (_, String categoryId) {
        final Either<Failure, ProductListAndLoadMoreEntity>
        categoryItemsListAndButtonStatusEither =
            cubit.categoriesProducts[categoryId]!;
        final Failure failure = categoryItemsListAndButtonStatusEither
            .swap()
            .getOrElse(() => throw Exception());
        return MessageBuilder(message: failure.message);
      },
    );
  }
}
