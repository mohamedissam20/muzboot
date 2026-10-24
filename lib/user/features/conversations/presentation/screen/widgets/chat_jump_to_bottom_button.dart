import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ChatJumpToBottomButton extends StatelessWidget {
  final bool isVisible;
  final int unreadCount;
  final VoidCallback onPressed;

  const ChatJumpToBottomButton({
    super.key,
    required this.isVisible,
    required this.unreadCount,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 180),
        child: IgnorePointer(
          ignoring: !isVisible,
          child: SizedBox(
            width: 48.r,
            height: 48.r,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).cardColor,
                    border: Border.all(
                      color: ColorManager.themeReverseColor(
                        context: context,
                      ).withValues(alpha: 0.1),
                      width: 1.r,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 10.r,
                        offset: Offset(0, 3.h),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22.r),
                      onTap: onPressed,
                      child: Center(
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 26.r,
                          color: ColorManager.themeReverseColor(
                            context: context,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    top: -4.h,
                    right: -2.w,
                    child: AnimatedScale(
                      scale: unreadCount > 0 ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.elasticOut,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 2.h,
                        ),
                        constraints: BoxConstraints(
                          minWidth: 20.r,
                          minHeight: 20.r,
                        ),
                        decoration: BoxDecoration(
                          color: ColorManager.appMainColor(context: context),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: Theme.of(context).cardColor,
                            width: 1.5.r,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: ColorManager.appMainColor(
                                context: context,
                              ).withValues(alpha: 0.4),
                              blurRadius: 4.r,
                              offset: Offset(0, 1.h),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          style: TextStyles.font10Bold(context: context)
                              .copyWith(
                                color: ColorManager.themeSameColor(
                                  context: context,
                                ),
                                height: 1.1,
                              ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
