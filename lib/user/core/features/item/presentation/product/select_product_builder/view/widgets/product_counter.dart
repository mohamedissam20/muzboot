import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/counter_builder.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ProductCounter extends StatelessWidget {
  final ProductEntity product;
  const ProductCounter({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final SelectProductCubit cubit = SelectProductCubit.get(context);
    return Column(
      children: [
        Text("Counter :", style: TextStyles.font18SemiBold(context: context)),
        SizedBox(height: 8.r),
        BlocSelector<
          SelectProductCubit,
          SelectProductStates,
          ({int counter, bool startLoading})
        >(
          selector: (state) =>
              (counter: state.counter, startLoading: state.startLoading),
          builder: (context, ({int counter, bool startLoading}) state) =>
              CounterBuilder(
                counter: state.counter,
                maxPieces: product.productMaxPieces,
                startLoading: state.startLoading,
                increaseCounter: () => cubit.increaseCounter(product),
                decreaseCounter: () => cubit.decreaseCounter(product),
              ),
        ),
      ],
    );
  }
}
