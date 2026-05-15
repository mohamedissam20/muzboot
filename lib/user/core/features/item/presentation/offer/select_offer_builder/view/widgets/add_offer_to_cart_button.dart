import 'dart:io';

import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

class AddOfferToCartButton extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  const AddOfferToCartButton({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      SelectOfferCubit,
      SelectOfferStates,
      ({int checkedProductsLength, bool startLoading})
    >(
      selector: (SelectOfferStates state) => (
        checkedProductsLength: state.checkedProducts.length,
        startLoading: state.startLoading,
      ),
      builder:
          (
            BuildContext notesBuilderContext,
            ({int checkedProductsLength, bool startLoading})
            addOfferButtonModel,
          ) {
            return ConditionalBuilder(
              condition: !addOfferButtonModel.startLoading,
              builder: (_) => SharedButton(
                text: "Add To Cart",
                func:
                    addOfferButtonModel.checkedProductsLength <
                        offer.offerProducts.length
                    ? null
                    : AppConstants.user == null
                    ? () {
                        context.trackedPush(
                          Routes.registerScreen,
                          extra: true,
                        );
                      }
                    : () {
                        SelectOfferCubit.get(
                          notesBuilderContext,
                        ).addButton(offer);
                      },
              ),
              fallback: (context) => Column(
                children: [
                  SizedBox(width: double.infinity),
                  Platform.isIOS
                      ? CupertinoActivityIndicator()
                      : CircularProgressIndicator(),
                ],
              ),
            );
          },
    );
  }
}
