import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ConversationsEmptyView extends StatelessWidget {
  final VoidCallback onRefresh;

  const ConversationsEmptyView({
    super.key,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.r),
              decoration: BoxDecoration(
                color: ColorManager.appMainColor(context: context).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 64.r,
                color: ColorManager.appMainColor(context: context),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'No conversations yet',
              style: TextStyles.font18SemiBold(context: context),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'When you start a chat with someone or make an inquiry, it will appear here.',
              style: TextStyles.font14Regular(context: context).copyWith(
                color: ColorManager.themeReverseColor(context: context).withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: Icon(Icons.refresh_rounded, size: 18.r),
              label: Text('Refresh', style: TextStyles.font14Regular(context: context)),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
