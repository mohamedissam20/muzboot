import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';
import 'package:shopping/user/core/text_form_fields/notes_or_description_text_field.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ProductNotes extends StatelessWidget {
  const ProductNotes({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          "Notes : ",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font18SemiBold(context: context),
        ),
        SizedBox(height: 5.r),
        BlocSelector<SelectProductCubit, SelectProductStates, bool>(
          selector: (SelectProductStates state) => state.startLoading,
          builder: (BuildContext notesBuilderContext, bool startLoading) {
            return NotesOrDescriptionTextField(
              controller: SelectProductCubit.get(
                notesBuilderContext,
              ).notesController,
              enable: !startLoading,
              label: "",
            );
          },
        ),
      ],
    );
  }
}
