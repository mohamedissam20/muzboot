import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/brand_offers_failure.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/brand_offers_list_and_load_more_button.dart';

class BrandOffersBuilder extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const BrandOffersBuilder({
    super.key,
    required this.itemsScreenParametersEntity,
  });

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return ConditionalBuilder(
      condition: cubit.brandOffers!.isLeft(),
      builder: (_) => const BrandOffersFailure(),
      fallback: (_) => BrandOffersListAndLoadMoreButton(
        itemsScreenParametersEntity: itemsScreenParametersEntity,
      ),
    );
  }
}
