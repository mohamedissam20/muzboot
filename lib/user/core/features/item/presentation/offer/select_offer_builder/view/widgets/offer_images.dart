import 'package:flutter/material.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/images_builder/view/images_builder.dart';

class OfferImages extends StatelessWidget {
  const OfferImages({super.key});

  @override
  Widget build(BuildContext context) {
    final SelectOfferCubit cubit = SelectOfferCubit.get(context);
    return ImagesBuilder(images: cubit.images);
  }
}
