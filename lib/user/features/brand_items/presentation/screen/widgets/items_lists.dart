import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/views/search_toggleable_view.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/views/widgets/just_search_bar_text_form_field_ui.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/categories_items_and_offers_list.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/catigories.dart';

import '../brand_item_constants.dart';

class ItemsLists extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const ItemsLists({super.key, required this.itemsScreenParametersEntity});

  @override
  Widget build(BuildContext context) {
    BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return BlocSelector<BrandItemsCubit, BrandItemsStates,bool>(
      selector: (BrandItemsStates state) => state.isSearchState,
      builder: (BuildContext context, bool isSearchState) {
        return SearchToggleableView(
          onCancelPressed: cubit.cancelSearchState,
          isSearchState: isSearchState,
          child: RefreshIndicator(
            displacement: 0,
            edgeOffset: BrandItemConstants.floatingHeight,
            onRefresh: () async {
              String activeCategoryId = cubit.state.selectedCategory ?? "";
              if (activeCategoryId.isNotEmpty) {
                // Fire and forget: Do not await so the spinner hides instantly!
                cubit.getCategoryProductsOrBrandOffers(
                  partitionId: itemsScreenParametersEntity.partitionId,
                  brandId: itemsScreenParametersEntity.brandEntity.brandId!,
                  categoryId: activeCategoryId,
                );
              }
              return Future.value();
            },
            child: Stack(
              children: [
                CategoriesItemsAndOffersList(
                  itemsScreenParametersEntity: itemsScreenParametersEntity,
                ),
                BlocSelector<BrandItemsCubit, BrandItemsStates, double>(
                  selector: (BrandItemsStates state) => state.topBarOffset,
                  builder: (BuildContext context, double topBarOffset) {
                    return Positioned(
                      top: topBarOffset,
                      left: 0,
                      right: 0,
                      child: Container(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: EdgeInsetsDirectional.only(
                                start: 8.r,
                                end: 8.r,
                                top: 8.r,
                              ),
                              child: JustSearchBarTextFormFieldUI(
                                setSearchState: cubit.searchState,
                              ),
                            ),
                            Categories(
                              itemsScreenParametersEntity:
                              itemsScreenParametersEntity,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
