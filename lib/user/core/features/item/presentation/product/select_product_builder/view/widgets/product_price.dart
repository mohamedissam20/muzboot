import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ProductPrice extends StatelessWidget {
  const ProductPrice({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<SelectProductCubit, SelectProductStates, num>(
      selector: (state) => state.productPrice,
      builder: (context, productPrice) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Total Price:",
              style: TextStyles.font18SemiBold(context: context),
            ),
            SizedBox(width: 6.r),
            Text(
              "${productPrice.toStringAsFixed(1)} EGP",
              style: TextStyles.font20SemiBold(context: context),
            ),
          ],
        );
      },
    );
  }
}
