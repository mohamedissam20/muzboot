import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/category_products_list_and_load_more_button.dart';

import '../brand_items_screen.dart';

class CategoryProductsBuilder extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const CategoryProductsBuilder({
    super.key,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<BrandItemsCubit, BrandItemsStates, String>(
      selector: (BrandItemsStates state) => state.selectedCategory!,
      builder: (_, selectedCategory) => CategoryProductsListAndLoadMoreButton(
        categoryId: selectedCategory,
        itemsScreenParametersEntity: itemsScreenParametersEntity,
      ),
    );
  }
}
