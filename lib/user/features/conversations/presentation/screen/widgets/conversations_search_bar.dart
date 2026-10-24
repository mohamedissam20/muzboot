import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ConversationsSearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final TextEditingController controller;

  const ConversationsSearchBar({
    super.key,
    required this.onChanged,
    required this.onClear,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: ColorManager.themeReverseColor(
                context: context,
              ).withValues(alpha: 0.1),
            ),
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: TextStyles.font14Regular(context: context),
            decoration: InputDecoration(
              hintText: 'Search conversations...',
              hintStyle: TextStyles.font14Regular(context: context).copyWith(
                color: ColorManager.themeReverseColor(
                  context: context,
                ).withValues(alpha: 0.4),
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: ColorManager.themeReverseColor(
                  context: context,
                ).withValues(alpha: 0.5),
                size: 22.r,
              ),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(Icons.clear_rounded, size: 18.r),
                      onPressed: onClear,
                    ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 12.h,
              ),
            ),
          ),
        );
      },
    );
  }
}
