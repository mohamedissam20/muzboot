import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/controller/search_products_and_offers_cubit.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/controller/search_products_and_offers_states.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class CancelButton extends StatelessWidget {
  final void Function() onCancelPressed;
  const CancelButton({super.key, required this.onCancelPressed});

  @override
  Widget build(BuildContext context) {
    final SearchProductsAndOffersCubit cubit = context.read<SearchProductsAndOffersCubit>();
    return Padding(
      padding: EdgeInsets.all(8.0.r),
      child: GestureDetector(
        onTap: (){
          cubit.controller.clear();
          cubit.emit(SearchProductsAndOffersStates.initial());
          onCancelPressed();
        },
        child: Text(
          'Cancel',
          style: TextStyles.font15Regular(context: context),
        ),
      ),
    );
  }
}
