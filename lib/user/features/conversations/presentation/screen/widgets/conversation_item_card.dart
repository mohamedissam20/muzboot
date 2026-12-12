import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';

class ConversationItemCard extends StatelessWidget {
  final ConversationSummaryEntity summary;
  final String? otherUserName;
  final String? otherUserImage;
  final bool isUserLoading;
  final bool isOtherUserTyping;
  final VoidCallback onTap;

  const ConversationItemCard({
    super.key,
    required this.summary,
    this.otherUserName,
    this.otherUserImage,
    this.isUserLoading = false,
    this.isOtherUserTyping = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final otherUserId = summary.otherUserId;
    final shortId = otherUserId.length > 8
        ? otherUserId.substring(0, 8)
        : otherUserId;
    final fallbackName = shortId.isEmpty
        ? 'Chat #${summary.id}'
        : 'User: $shortId';
    final displayName = otherUserName?.trim().isNotEmpty == true
        ? otherUserName!.trim()
        : isUserLoading
        ? 'Loading profile…'
        : fallbackName;
    final imageUrl = otherUserImage?.trim();
    final activityAt = summary.lastActivityAt;
    final timeStr = activityAt > 0
        ? _formatDateTime(
            DateTime.fromMillisecondsSinceEpoch(activityAt, isUtc: true),
          )
        : '';
    final snippet = isOtherUserTyping
        ? 'Typing...'
        : (summary.lastMessageContent ?? 'No messages yet');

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
              color: ColorManager.themeReverseColor(
                context: context,
              ).withValues(alpha: 0.04),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26.r,
              backgroundColor: ColorManager.appMainColor(
                context: context,
              ).withValues(alpha: 0.15),
              child: imageUrl?.isNotEmpty == true
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: imageUrl!,
                        width: 52.r,
                        height: 52.r,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => _buildAvatarFallback(
                          context,
                          displayName,
                          isLoading: isUserLoading,
                        ),
                        errorWidget: (_, _, _) =>
                            _buildAvatarFallback(context, displayName),
                      ),
                    )
                  : _buildAvatarFallback(
                      context,
                      displayName,
                      isLoading: isUserLoading,
                    ),
            ),
            SizedBox(width: 14.w),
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
                      color: isOtherUserTyping
                          ? ColorManager.appMainColor(context: context)
                          : ColorManager.themeReverseColor(
                              context: context,
                            ).withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            if (summary.unreadCount > 0) ...[
              Container(
                constraints: BoxConstraints(minWidth: 20.r, minHeight: 20.r),
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: ColorManager.appMainColor(context: context),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  summary.unreadCount > 99 ? '99+' : '${summary.unreadCount}',
                  style: TextStyles.font10Regular(context: context).copyWith(
                    color: ColorManager.themeSameColor(context: context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
            ],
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

  Widget _buildAvatarFallback(
    BuildContext context,
    String displayName, {
    bool isLoading = false,
  }) {
    if (isLoading) {
      return SizedBox(
        width: 20.r,
        height: 20.r,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: ColorManager.appMainColor(context: context),
        ),
      );
    }

    return Text(
      displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
      style: TextStyles.font18SemiBold(
        context: context,
      ).copyWith(color: ColorManager.appMainColor(context: context)),
    );
  }

  String _formatDateTime(DateTime dt) {
    final DateTime utcDateTime = dt.toUtc();
    final DateTime nowUtc = DateTime.now().toUtc();
    final Duration diff = nowUtc.difference(utcDateTime);
    if (diff.inDays == 0) {
      final int hour = utcDateTime.hour > 12
          ? utcDateTime.hour - 12
          : (utcDateTime.hour == 0 ? 12 : utcDateTime.hour);
      final String period = utcDateTime.hour >= 12 ? 'PM' : 'AM';
      final String min = utcDateTime.minute.toString().padLeft(2, '0');
      return '$hour:$min $period';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${utcDateTime.day}/${utcDateTime.month}';
    }
  }
}
