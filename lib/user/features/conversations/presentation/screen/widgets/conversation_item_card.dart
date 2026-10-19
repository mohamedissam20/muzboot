import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';

class ConversationItemCard extends StatelessWidget {
  final String conversationId;
  final ConversationSummaryEntity? summary;
  final VoidCallback onTap;

  const ConversationItemCard({
    super.key,
    required this.conversationId,
    this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final otherUserId = summary?.otherUserId;
    final shortId = otherUserId == null
        ? null
        : (otherUserId.length > 8 ? otherUserId.substring(0, 8) : otherUserId);
    final displayName = shortId == null
        ? 'Chat #$conversationId'
        : 'User: $shortId';
    final activityAt = summary?.lastActivityAt ?? 0;
    final timeStr = activityAt > 0
        ? _formatDateTime(DateTime.fromMillisecondsSinceEpoch(activityAt))
        : '';
    final snippet = summary?.lastMessageContent ?? 'No messages yet';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 26.r,
              backgroundColor: ColorManager.appMainColor(
                context: context,
              ).withValues(alpha: 0.15),
              child: Text(
                displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
                style: TextStyles.font18SemiBold(
                  context: context,
                ).copyWith(color: ColorManager.appMainColor(context: context)),
              ),
            ),
            SizedBox(width: 14.w),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.font16Bold(context: context),
                        ),
                      ),
                      if (timeStr.isNotEmpty)
                        Text(
                          timeStr,
                          style: TextStyles.font12Regular(context: context)
                              .copyWith(
                                color: ColorManager.themeReverseColor(
                                  context: context,
                                ).withValues(alpha: 0.5),
                              ),
                        ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    snippet,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.font14Regular(context: context).copyWith(
                      color: ColorManager.themeReverseColor(
                        context: context,
                      ).withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              Icons.chevron_right_rounded,
              color: ColorManager.themeReverseColor(
                context: context,
              ).withValues(alpha: 0.3),
              size: 20.r,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      final min = dt.minute.toString().padLeft(2, '0');
      return '$hour:$min $period';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${dt.day}/${dt.month}';
    }
  }
}
