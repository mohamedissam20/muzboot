import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/widgets/message_builder.dart';

class BrandOffersFailure extends StatelessWidget {
  const BrandOffersFailure({super.key});

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    final Failure failure = cubit.brandOffers!.swap().getOrElse(
          () => throw Exception(),
        );
    return MessageBuilder(message: failure.message);
  }
}