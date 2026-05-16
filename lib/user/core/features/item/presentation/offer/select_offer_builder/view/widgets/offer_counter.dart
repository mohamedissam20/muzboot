import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/counter_builder.dart';

class OfferCounter extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  const OfferCounter({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final SelectOfferCubit cubit = SelectOfferCubit.get(context);
    return BlocSelector<
      SelectOfferCubit,
      SelectOfferStates,
      ({int counter, bool startLoading})
    >(
      selector: (state) =>
          (counter: state.counter, startLoading: state.startLoading),
      builder: (context, ({int counter, bool startLoading}) counterModel) {
        return CounterBuilder(
          counter: counterModel.counter,
          maxPieces: offer.offerMaxPieces,
          startLoading: counterModel.startLoading,
          increaseCounter: () => cubit.increaseCounter(offer),
          decreaseCounter: () => cubit.decreaseCounter(offer),
        );
      },
    );
  }
}
