import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';

class MessageBubbleWidget extends StatelessWidget {
  final MessageEntity message;
  final VoidCallback? onRetry;
  final Key? bubbleKey;

  const MessageBubbleWidget({
    super.key,
    required this.message,
    this.onRetry,
    this.bubbleKey,
  });

  @override
  Widget build(BuildContext context) {
    final currentUserId = AppConstants.user?.id ?? '';
    final isMe = message.senderId == currentUserId;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            child: Container(
              key: bubbleKey,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: isMe
                    ? ColorManager.appMainColor(context: context)
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(18.r),
                  topRight: Radius.circular(18.r),
                  bottomLeft: isMe
                      ? Radius.circular(18.r)
                      : Radius.circular(4.r),
                  bottomRight: isMe
                      ? Radius.circular(4.r)
                      : Radius.circular(18.r),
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
              child: Column(
                crossAxisAlignment: isMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    message.content,
                    style: TextStyles.font14Regular(context: context).copyWith(
                      color: isMe
                          ? ColorManager.themeSameColor(context: context)
                          : ColorManager.themeReverseColor(context: context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(
                          isMe
                              ? message.createdAt
                              : (message.deliveredAt ?? message.postedAt),
                        ),
                        style: TextStyles.font10Regular(context: context)
                            .copyWith(
                              color: isMe
                                  ? ColorManager.themeSameColor(
                                      context: context,
                                    ).withValues(alpha: 0.7)
                                  : ColorManager.themeReverseColor(
                                      context: context,
                                    ).withValues(alpha: 0.5),
                            ),
                      ),
                      if (isMe) ...[
                        SizedBox(width: 4.w),
                        _buildSendStatus(context),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendStatus(BuildContext context) {
    if (message.isPending) {
      return SizedBox(
        width: 12.r,
        height: 12.r,
        child: CircularProgressIndicator(
          strokeWidth: 1.7.r,
          color: ColorManager.themeSameColor(
            context: context,
          ).withValues(alpha: 0.8),
        ),
      );
    }

    if (message.isFailed) {
      return InkWell(
        onTap: onRetry,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(2.r),
          child: Tooltip(
            message: 'Retry sending',
            child: Icon(
              Icons.refresh_rounded,
              size: 16.r,
              color: Colors.amberAccent,
            ),
          ),
        ),
      );
    }

    final isDelivered = message.deliveredAt != null;
    return Icon(
      isDelivered ? Icons.done_all_rounded : Icons.done_rounded,
      size: 14.r,
      color: message.isSeen
          ? Colors.lightBlueAccent
          : ColorManager.themeSameColor(
              context: context,
            ).withValues(alpha: 0.7),
    );
  }

  String _formatTime(DateTime dt) {
    final DateTime utcDateTime = dt.toUtc();
    final String day = utcDateTime.day.toString().padLeft(2, '0');
    final String month = utcDateTime.month.toString().padLeft(2, '0');
    final String hour = utcDateTime.hour.toString().padLeft(2, '0');
    final String minute = utcDateTime.minute.toString().padLeft(2, '0');
    return '$day/$month/${utcDateTime.year} $hour:$minute UTC';
  }
}
