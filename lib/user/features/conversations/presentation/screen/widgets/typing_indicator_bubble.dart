import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_states.dart';

class TypingIndicatorBubble extends StatefulWidget {
  const TypingIndicatorBubble({super.key});

  @override
  State<TypingIndicatorBubble> createState() => _TypingIndicatorBubbleState();
}

class _TypingIndicatorBubbleState extends State<TypingIndicatorBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dotsController;

  @override
  void initState() {
    super.initState();
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ChatCubit, ChatStates, bool>(
      selector: (state) => state.isOtherUserTyping,
      builder: (context, isTyping) {
        if (isTyping && !_dotsController.isAnimating) {
          _dotsController.repeat();
        } else if (!isTyping && _dotsController.isAnimating) {
          _dotsController.stop();
        }

        return AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: isTyping
              ? Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 4.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(18.r),
                            topRight: Radius.circular(18.r),
                            bottomLeft: Radius.circular(4.r),
                            bottomRight: Radius.circular(18.r),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: ColorManager.themeReverseColor(
                                context: context,
                              ).withValues(alpha: 0.05),
                              blurRadius: 4.r,
                              offset: Offset(0, 1.h),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildBouncingDot(0),
                            SizedBox(width: 4.w),
                            _buildBouncingDot(1),
                            SizedBox(width: 4.w),
                            _buildBouncingDot(2),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity, height: 0),
        );
      },
    );
  }

  Widget _buildBouncingDot(int index) {
    return AnimatedBuilder(
      animation: _dotsController,
      builder: (context, child) {
        final t = _dotsController.value * 2 * pi;
        final wave = sin(t - (index * 0.7));
        final normalized = wave.clamp(0.0, 1.0);
        final yOffset = -normalized * 4.h;
        final opacity = 0.35 + (normalized * 0.65);

        return Transform.translate(
          offset: Offset(0, yOffset),
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 7.r,
              height: 7.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ColorManager.themeReverseColor(
                  context: context,
                ).withValues(alpha: 0.7),
              ),
            ),
          ),
        );
      },
    );
  }
}
