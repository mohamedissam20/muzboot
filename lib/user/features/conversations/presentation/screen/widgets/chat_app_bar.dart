import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? imageUrl;
  final bool isOtherUserOnline;
  final bool isOtherUserTyping;
  final int? lastSeenAt;
  final bool isPresenceConnected;

  const ChatAppBar({
    super.key,
    required this.title,
    this.imageUrl,
    required this.isOtherUserOnline,
    required this.isOtherUserTyping,
    required this.lastSeenAt,
    required this.isPresenceConnected,
  });

  @override
  Size get preferredSize => Size.fromHeight(60.h);

  @override
  Widget build(BuildContext context) {
    final profileImageUrl = imageUrl?.trim();
    final statusColor = isOtherUserOnline || isOtherUserTyping
        ? Colors.green
        : ColorManager.themeReverseColor(
            context: context,
          ).withValues(alpha: 0.5);

    return AppBar(
      elevation: 0.5,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20.r,
          color: ColorManager.themeReverseColor(context: context),
        ),
        onPressed: () => context.pop(),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius: 18.r,
            backgroundColor: ColorManager.appMainColor(
              context: context,
            ).withValues(alpha: 0.15),
            child: profileImageUrl?.isNotEmpty == true
                ? ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: profileImageUrl!,
                      width: 36.r,
                      height: 36.r,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => _buildAvatarFallback(context),
                      errorWidget: (_, _, _) => _buildAvatarFallback(context),
                    ),
                  )
                : _buildAvatarFallback(context),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.font16Bold(context: context),
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Container(
                      width: 8.r,
                      height: 8.r,
                      decoration: BoxDecoration(
                        color: isOtherUserOnline || isOtherUserTyping
                            ? Colors.green
                            : ColorManager.grey(context: context),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    _PresenceStatusText(
                      isOnline: isOtherUserOnline,
                      isTyping: isOtherUserTyping,
                      lastSeenAt: lastSeenAt,
                      isPresenceConnected: isPresenceConnected,
                      color: statusColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarFallback(BuildContext context) {
    return Text(
      title.isNotEmpty ? title[0].toUpperCase() : '?',
      style: TextStyles.font14Bold(
        context: context,
      ).copyWith(color: ColorManager.appMainColor(context: context)),
    );
  }
}

class _PresenceStatusText extends StatefulWidget {
  final bool isOnline;
  final bool isTyping;
  final int? lastSeenAt;
  final bool isPresenceConnected;
  final Color color;

  const _PresenceStatusText({
    required this.isOnline,
    required this.isTyping,
    required this.lastSeenAt,
    required this.isPresenceConnected,
    required this.color,
  });

  @override
  State<_PresenceStatusText> createState() => _PresenceStatusTextState();
}

class _PresenceStatusTextState extends State<_PresenceStatusText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted && !widget.isOnline && !widget.isTyping) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _statusText() {
    if (widget.isTyping) return 'Typing...';
    if (widget.isOnline) return 'Online';
    final timestamp = widget.lastSeenAt;
    if (timestamp != null) {
      final lastSeen = DateTime.fromMillisecondsSinceEpoch(
        timestamp,
        isUtc: true,
      );
      final difference = DateTime.now().toUtc().difference(lastSeen);
      if (difference.isNegative || difference.inMinutes < 1) {
        return 'Last seen just now';
      }
      if (difference.inHours < 1) {
        return 'Last seen ${difference.inMinutes}m ago';
      }
      if (difference.inDays < 1) {
        return 'Last seen ${difference.inHours}h ago';
      }
      return 'Last seen ${lastSeen.day}/${lastSeen.month}';
    }
    return widget.isPresenceConnected ? 'Offline' : 'Connecting...';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _statusText(),
      style: TextStyles.font10Regular(
        context: context,
      ).copyWith(color: widget.color),
    );
  }
}
