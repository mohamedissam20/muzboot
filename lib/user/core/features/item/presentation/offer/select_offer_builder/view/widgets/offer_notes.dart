import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/text_form_fields/notes_or_description_text_field.dart';

class OfferNotes extends StatelessWidget {
  const OfferNotes({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<SelectOfferCubit, SelectOfferStates, bool>(
      selector: (SelectOfferStates state) => state.startLoading,
      builder: (BuildContext notesBuilderContext, bool startLoading) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Notes : ",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(fontSize: 19.r),
            ),
            SizedBox(height: 5.h),
            NotesOrDescriptionTextField(
              controller: SelectOfferCubit.get(
                notesBuilderContext,
              ).notesController,
              enable: !startLoading,
              label: "",
            ),
          ],
        );
      },
    );
  }
}
