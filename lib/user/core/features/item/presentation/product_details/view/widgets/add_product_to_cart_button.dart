import 'dart:io';

import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/presentation/product_details/controller/select_product_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/product_details/controller/select_product_states.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:go_router/go_router.dart';

class AddProductToCartButton extends StatelessWidget {
  final ProductEntity product;
  const AddProductToCartButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final SelectProductCubit cubit = SelectProductCubit.get(context);
    return BlocSelector<
      SelectProductCubit,
      SelectProductStates,
      ({int selectedSpecifiesLength, bool startLoading})
    >(
      selector: (SelectProductStates state) => (
        selectedSpecifiesLength: state.selectedSpecifies.length,
        startLoading: state.startLoading,
      ),
      builder:
          (
            BuildContext addButtonBuilderContext,
            ({int selectedSpecifiesLength, bool startLoading}) addButton,
          ) {
            return ConditionalBuilder(
              condition: !addButton.startLoading,
              builder: (_) => SharedButton(
                text: "Add To Cart",
                func:
                    addButton.selectedSpecifiesLength !=
                        product.productSpecifies.length
                    ? null
                    : AppConstants.user == null
                    ? () {
                        context.push(AuthenticationRoutePaths.registerScreen, extra: true);
                      }
                    : () => cubit.addButton(product),
              ),
              fallback: (_) => Column(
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
