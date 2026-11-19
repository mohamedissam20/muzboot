import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';

import '../../../../../core/utils/color_manager.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../controller/brand_items_cubit.dart';

class InitializingListFailure extends StatelessWidget {
  final Failure failure;
  final String categoryId;
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const InitializingListFailure({super.key,required this.failure, required this.categoryId, required this.itemsScreenParametersEntity});

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            failure.message,
            style: TextStyles.font14Regular(context: context),
            textAlign: TextAlign.center,
          ),
          GestureDetector(
            onTap: ()async{
              cubit.selectCategory(
                partitionId: itemsScreenParametersEntity.partitionId,
                brandId: itemsScreenParametersEntity.brandEntity.brandId!,
                categoryId: categoryId,
              );
            },
            child: Icon(
              Icons.refresh,
              size: 20.r,
              color: ColorManager.themeReverseColor(context: context),
            ),
          ),
        ],
      ),
    );
  }
}
