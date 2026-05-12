import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' hide SearchBar;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/app_bar_leading_button.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/categories_items_and_offers_list.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/catigories.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/message_builder.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/screen_title.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/search_bar.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/searched_items_list.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';

class SearchModel extends Equatable {
  final String? searchWord;
  final List<RealValuesAbstractClass>? searchedItems;

  const SearchModel({required this.searchWord, required this.searchedItems});

  @override
  List<Object?> get props => [searchWord, searchedItems];
}

class ItemsScreenParametersEntity {
  final String partitionId;
  final BrandEntity brandEntity;

  const ItemsScreenParametersEntity({
    required this.partitionId,
    required this.brandEntity,
  });
}

class BrandItemsScreen extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const BrandItemsScreen({
    super.key,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext navigationContext) {
    BrandItemsCubit cubit = navigationContext.read<BrandItemsCubit>();

    return Scaffold(
      appBar: AppBar(
        leading: const AppBarLeadingButton(),
        title: ScreenTitle(
          itemsScreenParametersEntity: itemsScreenParametersEntity,
        ),
      ),
      body: AfterLoadingCustomWidget<BrandItemsCubit, BrandItemsStates>(
        selector: (BrandItemsStates state) => state.loadingState,
        refreshFunction: () async {
          await cubit.getCategories(
            partitionId: itemsScreenParametersEntity.partitionId,
            brandEntity: itemsScreenParametersEntity.brandEntity,
          );
        },
        builder: (_) => BlocSelector<BrandItemsCubit, BrandItemsStates, bool>(
          selector: (BrandItemsStates state) => state.isSearchState,
          builder: (BuildContext screenContext, bool isSearchState) {
            return BackScreen(
              showBackDialog: false,
              blockBackWhileLoading: false,
              specialBackFunction: () {
                if (isSearchState) {
                  cubit.cancelSearchState();
                } else {
                  navigationContext.pop();
                }
              },
              child: ConditionalBuilder(
                condition: cubit.categories.isNotEmpty,
                builder: (_) => RefreshIndicator(
                  onRefresh: () async {
                    FocusScope.of(screenContext).unfocus();
                    cubit.cancelSearchState();
                    await cubit.getCategories(
                      partitionId: itemsScreenParametersEntity.partitionId,
                      brandEntity: itemsScreenParametersEntity.brandEntity,
                    );
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        const SearchBar(),
                        ConditionalBuilder(
                          condition: isSearchState,
                          builder: (_) => const SearchedItemsList(),
                          fallback: (_) => Column(
                            children: [
                              Categories(itemsScreenParametersEntity:
                              itemsScreenParametersEntity,),
                              CategoriesItemsAndOffersList(
                                itemsScreenParametersEntity:
                                    itemsScreenParametersEntity,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                fallback: (_) =>
                    const MessageBuilder(message: "No categories yet"),
              ),
            );
          },
        ),
      ),
    );
  }
}
