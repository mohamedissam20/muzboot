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
import 'package:shopping/user/core/components/auto_height_column.dart';

class ItemsLists extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const ItemsLists({super.key, required this.itemsScreenParametersEntity});

  @override
  Widget build(BuildContext context) {
    BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return BlocSelector<BrandItemsCubit, BrandItemsStates,bool>(
      selector: (BrandItemsStates state) => state.isSearchState,
      builder: (BuildContext context, bool isSearchState) {
        return SearchProductAndOffersBuilder(
          onCancelPressed: cubit.cancelSearchState,
          isSearchState: isSearchState,
          child: Stack(
            children: [
              SizedBox.expand(
                child: CategoriesItemsAndOffersList(
                  itemsScreenParametersEntity: itemsScreenParametersEntity,
                ),
              ),
              BlocSelector<BrandItemsCubit, BrandItemsStates, double>(
                selector: (BrandItemsStates state) => state.topBarOffset,
                builder: (BuildContext context, double topBarOffset) {
                  return Positioned(
                    top: topBarOffset,
                    left: 0,
                    right: 0,
                    child: AutoHeightColumn(
                      onHeightMeasured: (height) {
                        cubit.updateFloatingHeaderHeight(height);
                      },
                      children: [
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: 8.r,
                            end: 8.r,
                            // top: 8.r,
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
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
