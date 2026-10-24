import 'package:equatable/equatable.dart';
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
                              onPressed: () => cubit.start(),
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
                      onRefresh: () => cubit.start(),
                    );
                  }

                  return RefreshIndicator(
                    color: ColorManager.appMainColor(context: context),
                    onRefresh: () => cubit.start(),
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

class _ConversationItem extends StatelessWidget {
  final ConversationSummaryEntity summary;

  const _ConversationItem({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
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
