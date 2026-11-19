import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_states.dart';

class ChatConnectionBanner extends StatefulWidget {
  const ChatConnectionBanner({super.key});

  @override
  State<ChatConnectionBanner> createState() => _ChatConnectionBannerState();
}

class _ChatConnectionBannerState extends State<ChatConnectionBanner> {
  ChatConnectionStatus? _previousStatus;
  bool _showConnectionLifecycle = false;
  bool _showConnectedBriefly = false;
  Timer? _connectedTimer;

  @override
  void dispose() {
    _connectedTimer?.cancel();
    super.dispose();
  }

  void _handleStatusChange(ChatConnectionStatus currentStatus) {
    if (_previousStatus == currentStatus) return;

    final previousStatus = _previousStatus;
    if (currentStatus == ChatConnectionStatus.disconnected) {
      // Show connection state after an initial failure or a later disconnect.
      _showConnectionLifecycle = true;
      _connectedTimer?.cancel();
      _showConnectedBriefly = false;
    } else if (currentStatus == ChatConnectionStatus.connecting) {
      // The first connecting state belongs to normal chat startup and stays
      // hidden. A later reconnect after failure/disconnection is visible.
      if (previousStatus == ChatConnectionStatus.disconnected ||
          previousStatus == ChatConnectionStatus.connected) {
        _showConnectionLifecycle = true;
      }
      _connectedTimer?.cancel();
      _showConnectedBriefly = false;
    } else if (_showConnectionLifecycle) {
      _showConnectionLifecycle = false;
      _connectedTimer?.cancel();
      _showConnectedBriefly = true;
      _connectedTimer = Timer(const Duration(milliseconds: 1800), () {
        if (mounted) {
          setState(() => _showConnectedBriefly = false);
        }
      });
    }

    _previousStatus = currentStatus;
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ChatCubit, ChatStates, ChatConnectionStatus>(
      selector: (state) => state.connectionStatus,
      builder: (context, connectionStatus) {
        _handleStatusChange(connectionStatus);

        final isVisible =
            (_showConnectionLifecycle &&
                (connectionStatus == ChatConnectionStatus.connecting ||
                    connectionStatus == ChatConnectionStatus.disconnected)) ||
            _showConnectedBriefly;

        return AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOutCubic,
          child: isVisible
              ? ClipRect(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _buildBannerContent(
                      context,
                      _showConnectedBriefly
                          ? ChatConnectionStatus.connected
                          : connectionStatus,
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity, height: 0),
        );
      },
    );
  }

  Widget _buildBannerContent(
    BuildContext context,
    ChatConnectionStatus status,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor;
    final Color borderColor;
    final Color contentColor;
    final Widget leadingIcon;
    final String label;
    final bool showRetryAction;

    switch (status) {
      case ChatConnectionStatus.connecting:
        bgColor = isDark ? const Color(0xFF2B220B) : const Color(0xFFFFF8E1);
        borderColor = isDark
            ? const Color(0xFF4A3B12)
            : const Color(0xFFFFECB3);
        contentColor = isDark
            ? const Color(0xFFFFD54F)
            : const Color(0xFFE65100);
        leadingIcon = SizedBox(
          width: 12.r,
          height: 12.r,
          child: CircularProgressIndicator(
            strokeWidth: 1.8.r,
            color: contentColor,
          ),
        );
        label = 'Connecting...';
        showRetryAction = false;
        break;

      case ChatConnectionStatus.disconnected:
        bgColor = isDark ? const Color(0xFF331416) : const Color(0xFFFFEBEE);
        borderColor = isDark
            ? const Color(0xFF5C2327)
            : const Color(0xFFFFCDD2);
        contentColor = isDark
            ? const Color(0xFFEF5350)
            : const Color(0xFFC62828);
        leadingIcon = Icon(
          Icons.wifi_off_rounded,
          size: 14.r,
          color: contentColor,
        );
        label = 'Waiting for network...';
        showRetryAction = true;
        break;

      case ChatConnectionStatus.connected:
        bgColor = isDark ? const Color(0xFF102819) : const Color(0xFFE8F5E9);
        borderColor = isDark
            ? const Color(0xFF1B4D2E)
            : const Color(0xFFC8E6C9);
        contentColor = isDark
            ? const Color(0xFF66BB6A)
            : const Color(0xFF2E7D32);
        leadingIcon = Icon(
          Icons.check_circle_rounded,
          size: 14.r,
          color: contentColor,
        );
        label = 'Connected';
        showRetryAction = false;
        break;
    }

    return Container(
      key: ValueKey(status),
      width: double.infinity,
      height: 34.h,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          bottom: BorderSide(color: borderColor, width: 1.h),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          leadingIcon,
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              label,
              style: TextStyles.font12Medium(
                context: context,
              ).copyWith(color: contentColor, letterSpacing: 0.2),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (showRetryAction)
            InkWell(
              onTap: () => context.read<ChatCubit>().reconnect(),
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      size: 13.r,
                      color: contentColor,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Retry',
                      style: TextStyles.font11Bold(
                        context: context,
                      ).copyWith(color: contentColor),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
