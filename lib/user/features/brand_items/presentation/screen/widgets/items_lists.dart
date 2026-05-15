import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/views/geniric_page_contains_search.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/views/widgets/just_search_bar_text_form_field_ui.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/categories_items_and_offers_list.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/catigories.dart';

class ItemsLists extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const ItemsLists({super.key, required this.itemsScreenParametersEntity});

  @override
  Widget build(BuildContext context) {
    BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return GeniricPageContainsSearch<BrandItemsCubit, BrandItemsStates>(
      selector: (BrandItemsStates state) => state.isSearchState,
      onCancelPressed: () {
        cubit.cancelSearchState();
      },
      child: Column(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(start: 8.r, end: 8.r, top: 8.r),
            child: JustSearchBarTextFormFieldUI(
              setSearchState: cubit.searchState,
            ),
          ),
          Categories(itemsScreenParametersEntity: itemsScreenParametersEntity),
          Expanded(
            child: CategoriesItemsAndOffersList(
              itemsScreenParametersEntity: itemsScreenParametersEntity,
            ),
          ),
        ],
      ),
    );
  }
}
