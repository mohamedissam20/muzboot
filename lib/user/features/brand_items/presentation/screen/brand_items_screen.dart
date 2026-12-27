import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:material_ui/material_ui.dart' hide SearchBar;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/app_bar_leading_button.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/items_lists.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/message_builder.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/screen_title.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';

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
        isLoading: (BrandItemsStates state) => state.loadingState is Loading,
        loadingTitle: (BrandItemsStates state) => 'Loading this brand',
        loadingMessage: (BrandItemsStates state) => 'We’re getting its categories and products ready.',
        failureTitle: (BrandItemsStates state) => 'Couldn’t load this brand',
        failureMessage: (BrandItemsStates state) =>
            state.loadingState is FailureLoading
                ? (state.loadingState as FailureLoading).message
                : null,
        refreshFunction: () async {
          await cubit.getCategories(
            partitionId: itemsScreenParametersEntity.partitionId,
            brandEntity: itemsScreenParametersEntity.brandEntity,
          );
        },
        builder: (BuildContext pageContext, BrandItemsStates currentState) =>
            BlocSelector<BrandItemsCubit, BrandItemsStates, bool>(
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
                builder: (_) => ItemsLists(itemsScreenParametersEntity: itemsScreenParametersEntity),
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
