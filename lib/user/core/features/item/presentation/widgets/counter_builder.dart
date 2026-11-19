import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class CounterBuilder extends StatelessWidget {
  final int counter;
  final num? maxPieces;
  final bool startLoading;
  final Function() increaseCounter;
  final Function() decreaseCounter;
  const CounterBuilder({
    super.key,
    required this.counter,
    required this.maxPieces,
    required this.startLoading,
    required this.increaseCounter,
    required this.decreaseCounter,
  });

  @override
  Widget build(BuildContext context) {
    bool canDecrease = counter > 1 && !startLoading;
    bool canIncrease = maxPieces != null &&
        (maxPieces == 0 || counter < maxPieces!) &&
        !startLoading;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 8.r),
      decoration: BoxDecoration(
        color: ColorManager.appMainColorReverse(context: context),
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6.r,
            offset: Offset(0, 3.r),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: canDecrease ? decreaseCounter : null,
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: canDecrease
                    ? ColorManager.appMainColor(context: context)
                    : ColorManager.grey(context: context),
              ),
              child: Icon(
                Icons.remove,
                color: canDecrease
                    ? ColorManager.themeSameColor(context: context)
                    : ColorManager.themeReverseColor(context: context),
                size: 22.r,
              ),
            ),
          ),
          SizedBox(width: 10.r),
          Text(
            '$counter',
            style: TextStyles.font22SemiBold(context: context),
          ),
          SizedBox(width: 10.r),
          GestureDetector(
            onTap: canIncrease ? increaseCounter : null,
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: canIncrease
                    ? ColorManager.appMainColor(context: context)
                    : ColorManager.grey(context: context),
              ),
              child: Icon(
                Icons.add,
                color: canIncrease
                    ? ColorManager.themeSameColor(context: context)
                    : ColorManager.themeReverseColor(context: context),
                size: 22.r,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
