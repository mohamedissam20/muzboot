import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_parameters.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_states.dart';
import '../../../../core/utils/app_constants.dart';
import 'widgets/conversation_item_card.dart';
import 'widgets/conversations_empty_view.dart';
import 'widgets/conversations_search_bar.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
      context.read<ConversationsCubit>().loadOlderConversations();
    }
  }

  Future<void> _refreshConversations() async {
    _searchController.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    final refresh = context.read<ConversationsCubit>().start();
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    await refresh;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ConversationsCubit>();

    return Column(
      children: [
        ConversationsSearchBar(
          controller: _searchController,
          onChanged: (query) => cubit.updateSearch(query),
          onClear: () {
            _searchController.clear();
            cubit.updateSearch('');
          },
        ),
        Expanded(
          child:
              BlocSelector<
                ConversationsCubit,
                ConversationsStates,
                _ConversationsListData
              >(
                selector: (state) => _ConversationsListData(
                  loadingState: state.loadingState,
                  summariesById: state.summariesById,
                  searchQuery: state.searchQuery,
                ),
                builder: (context, data) {
                  if (data.loadingState is Loading &&
                      data.summariesById.isEmpty) {
                    return Center(
                      child: SizedBox(
                        width: 32.r,
                        height: 32.r,
                        child: CircularProgressIndicator(
                          color: ColorManager.appMainColor(context: context),
                          strokeWidth: 3,
                        ),
                      ),
                    );
                  }

                  if (data.loadingState is FailureLoading &&
                      data.summariesById.isEmpty) {
                    final msg = (data.loadingState as FailureLoading).message;
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 48.r,
                              color: ColorManager.error(context: context),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              msg,
                              style: TextStyles.font14Regular(context: context),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16.h),
                            OutlinedButton.icon(
                              onPressed: _refreshConversations,
                              icon: Icon(Icons.refresh_rounded, size: 18.r),
                              label: Text(
                                'Retry',
                                style: TextStyles.font14Regular(
                                  context: context,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // نعرض المحادثات المطابقة لنص البحث.
                  final query = data.searchQuery.toLowerCase().trim();
                  final sortedSummaries = data.summariesById.values.toList()
                    ..sort(
                      (a, b) => b.lastActivityAt.compareTo(a.lastActivityAt),
                    );
                  final displayedSummaries = sortedSummaries.where((summary) {
                    if (query.isEmpty) return true;
                    if (summary.id.toLowerCase().contains(query)) return true;
                    if (summary.otherUserId.toLowerCase().contains(query)) {
                      return true;
                    }
                    if (summary.lastMessageContent?.toLowerCase().contains(
                          query,
                        ) ==
                        true) {
                      return true;
                    }
                    return false;
                  }).toList();

                  if (displayedSummaries.isEmpty) {
                    return ConversationsEmptyView(
                      onRefresh: _refreshConversations,
                    );
                  }

                  return RefreshIndicator(
                    color: ColorManager.appMainColor(context: context),
                    onRefresh: _refreshConversations,
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      itemCount: displayedSummaries.length + 1,
                      itemBuilder: (context, index) {
                        if (index == displayedSummaries.length) {
                          return const _ConversationsFooterLoader();
                        }

                        final summary = displayedSummaries[index];
                        return _ConversationItem(
                          key: ValueKey(summary.id),
                          summary: summary,
                        );
                      },
                    ),
                  );
                },
              ),
        ),
      ],
    );
  }
}

class _ConversationItem extends StatefulWidget {
  final ConversationSummaryEntity summary;

  const _ConversationItem({super.key, required this.summary});

  @override
  State<_ConversationItem> createState() => _ConversationItemState();
}

class _ConversationItemState extends State<_ConversationItem> {
  static const _typingFreshness = Duration(seconds: 5);

  CancelToken? _typingCancelToken;
  StreamSubscription<Map<String, dynamic>>? _typingSubscription;
  Timer? _typingExpiryTimer;
  int? _lastTypingAt;
  int _typingRequestId = 0;
  bool _isOtherUserTyping = false;

  @override
  void initState() {
    super.initState();
    _listenToTyping();
  }

  @override
  void didUpdateWidget(covariant _ConversationItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.summary.id != widget.summary.id ||
        oldWidget.summary.otherUserId != widget.summary.otherUserId) {
      _listenToTyping();
    }
  }

  Future<void> _listenToTyping() async {
    final requestId = ++_typingRequestId;
    _typingCancelToken?.cancel();
    final previousSubscription = _typingSubscription;
    _typingSubscription = null;
    _typingExpiryTimer?.cancel();
    _lastTypingAt = null;
    _setTyping(false);
    await previousSubscription?.cancel();
    if (!mounted || requestId != _typingRequestId) return;

    final cancelToken = CancelToken();
    _typingCancelToken = cancelToken;
    final stream = await context
        .read<ConversationsCubit>()
        .listenTypingSnapshots(
          conversationId: widget.summary.id,
          cancelToken: cancelToken,
        );
    if (!mounted ||
        cancelToken.isCancelled ||
        requestId != _typingRequestId ||
        stream == null) {
      return;
    }

    _typingSubscription = stream.listen(
      _applyTypingSnapshot,
      onError: (Object _, StackTrace __) => _setTyping(false),
    );
  }

  void _applyTypingSnapshot(Map<String, dynamic> snapshot) {
    final userTyping = snapshot[widget.summary.otherUserId];
    final rawTimestamp = userTyping is Map ? userTyping['lastTypingAt'] : null;
    if (rawTimestamp is! num) {
      _lastTypingAt = null;
      _typingExpiryTimer?.cancel();
      _setTyping(false);
      return;
    }

    final lastTypingAt = rawTimestamp.toInt();
    if (lastTypingAt == _lastTypingAt) return;
    _lastTypingAt = lastTypingAt;

    final age = DateTime.now().millisecondsSinceEpoch - lastTypingAt;
    if (age > _typingFreshness.inMilliseconds) {
      _typingExpiryTimer?.cancel();
      _setTyping(false);
      return;
    }

    final remainingMilliseconds = age < 0
        ? _typingFreshness.inMilliseconds
        : _typingFreshness.inMilliseconds - age;
    _typingExpiryTimer?.cancel();
    _typingExpiryTimer = Timer(
      Duration(
        milliseconds: remainingMilliseconds > 0 ? remainingMilliseconds : 1,
      ),
      () => _setTyping(false),
    );
    _setTyping(true);
  }

  void _setTyping(bool isTyping) {
    if (!mounted || _isOtherUserTyping == isTyping) return;
    setState(() => _isOtherUserTyping = isTyping);
  }

  @override
  void dispose() {
    _typingRequestId++;
    _typingCancelToken?.cancel();
    _typingExpiryTimer?.cancel();
    unawaited(_typingSubscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    return BlocSelector<
      ConversationsCubit,
      ConversationsStates,
      _ConversationCardData
    >(
      selector: (state) => _ConversationCardData(
        participant: state.participantsById[summary.otherUserId],
        isLoading: state.loadingParticipantIds.contains(summary.otherUserId),
      ),
      builder: (context, data) {
        final participant = data.participant;
        final participantName = participant == null
            ? null
            : '${participant.firstname} ${participant.lastname}'.trim();
        final otherUserName = participantName?.isNotEmpty == true
            ? participantName
            : null;

        return ConversationItemCard(
          summary: summary,
          otherUserName: otherUserName,
          otherUserImage: participant?.image,
          isUserLoading: data.isLoading,
          isOtherUserTyping: _isOtherUserTyping,
          onTap: () {
            context.push(
              Routes.chatDetailsScreen,
              extra: ChatParameters(
                conversationId: summary.id,
                otherUserId: summary.otherUserId,
                otherUserName: otherUserName,
                otherUserImage: participant?.image,
              ),
            );
          },
        );
      },
    );
  }
}

class _ConversationsFooterLoader extends StatelessWidget {
  const _ConversationsFooterLoader();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ConversationsCubit, ConversationsStates, bool>(
      selector: (state) => state.isLoadingMore,
      builder: (context, isLoadingMore) {
        if (!isLoadingMore) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Center(
            child: SizedBox(
              width: 24.r,
              height: 24.r,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
    );
  }
}

class _ConversationsListData extends Equatable {
  final dynamic loadingState;
  final Map<String, ConversationSummaryEntity> summariesById;
  final String searchQuery;

  const _ConversationsListData({
    required this.loadingState,
    required this.summariesById,
    required this.searchQuery,
  });

  @override
  List<Object?> get props => [loadingState, summariesById, searchQuery];
}

class _ConversationCardData extends Equatable {
  final UserEntity? participant;
  final bool isLoading;

  const _ConversationCardData({
    this.participant,
    required this.isLoading,
  });

  @override
  List<Object?> get props => [participant, isLoading];
}
