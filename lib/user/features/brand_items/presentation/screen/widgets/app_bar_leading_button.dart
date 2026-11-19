import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';

class AppBarLeadingButton extends StatelessWidget {
  const AppBarLeadingButton({super.key});

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return BlocSelector<BrandItemsCubit, BrandItemsStates, bool>(
      selector: (BrandItemsStates state) => state.isSearchState,
      builder: (BuildContext backButtonContext, bool isSearchState) {
        return IconButton(
          onPressed: () {
            if (isSearchState) {
              cubit.cancelSearchState();
            } else {
              context.pop();
            }
          },
          padding: EdgeInsetsDirectional.zero,
          icon: Icon(
            Icons.arrow_back_ios,
            size: 24.r,
            color: ColorManager.themeReverseColor(context: backButtonContext),
          ),
        );
      },
    );
  }
}