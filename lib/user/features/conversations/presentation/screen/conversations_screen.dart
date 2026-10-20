import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_parameters.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_states.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConversationsCubit>().start();
    });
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Conversations',
          style: TextStyles.font20Bold(context: context),
        ),
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh_rounded,
              color: ColorManager.themeReverseColor(context: context),
            ),
            onPressed: () => cubit.start(),
          ),
        ],
      ),
      body: Column(
        children: [
          ConversationsSearchBar(
            controller: _searchController,
            onChanged: (val) => cubit.updateSearch(val),
            onClear: () {
              _searchController.clear();
              cubit.updateSearch('');
            },
          ),
          Expanded(
            child: BlocBuilder<ConversationsCubit, ConversationsStates>(
              builder: (context, state) {
                if (state.loadingState is Loading &&
                    state.summariesById.isEmpty) {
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

                if (state.loadingState is FailureLoading &&
                    state.summariesById.isEmpty) {
                  final msg = (state.loadingState as FailureLoading).message;
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 48.r,
                            color: Colors.red,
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
                              style: TextStyles.font14Regular(context: context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Filter conversations based on the search query.
                final query = state.searchQuery.toLowerCase().trim();
                final sortedSummaries = state.summariesById.values.toList()
                  ..sort(
                    (a, b) => b.lastActivityAt.compareTo(a.lastActivityAt),
                  );
                final displayedSummaries = sortedSummaries.where((summary) {
                  if (query.isEmpty) return true;
                  if (summary.id.toLowerCase().contains(query)) return true;
                  return summary.otherUserId.toLowerCase().contains(query) ==
                          true ||
                      summary.lastMessageContent?.toLowerCase().contains(
                            query,
                          ) ==
                          true;
                }).toList();

                if (displayedSummaries.isEmpty) {
                  return ConversationsEmptyView(onRefresh: () => cubit.start());
                }

                return RefreshIndicator(
                  color: ColorManager.appMainColor(context: context),
                  onRefresh: () => cubit.start(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    itemCount:
                        displayedSummaries.length +
                        (state.isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == displayedSummaries.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Center(
                            child: SizedBox(
                              width: 24.r,
                              height: 24.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                          ),
                        );
                      }

                      final summary = displayedSummaries[index];
                      final conversationId = summary.id;

                      return ConversationItemCard(
                        key: ValueKey(conversationId),
                        conversationId: conversationId,
                        summary: summary,
                        onTap: () {
                          final otherUserId = summary.otherUserId;
                          final otherUserName = otherUserId.length > 8
                              ? otherUserId.substring(0, 8)
                              : otherUserId;

                          context.push(
                            Routes.chatDetailsScreen,
                            extra: ChatParameters(
                              conversationId: conversationId,
                              otherUserId: otherUserId,
                              otherUserName: otherUserName,
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
