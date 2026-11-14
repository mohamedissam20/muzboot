import 'dart:async';

import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/models/conversation_summary_model.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/search_conversations_by_name_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_user_profile_use_case.dart';

import '../conversations_cubit.dart';

/// مسؤول عن إدارة شاشة قائمة المحادثات:
/// 1. الاستماع الحي لأحدث المحادثات عبر SSE.
/// 2. تحميل المحادثات الأقدم (Pagination).
/// 3. جلب وتخزين بيانات أطراف المحادثات (الاسم والصورة) بشكل غير متزامن على دفعات.
/// 4. تصفية نتائج البحث.
class ConversationsHandler {
  static const int pageSize = 50;

  final ConversationsCubit cubit;
  final ListenConversationsUseCase listenConversationsUseCase;
  final GetOlderConversationsUseCase getOlderConversationsUseCase;
  final SearchConversationsByNameUseCase searchConversationsByNameUseCase;
  final GetUserProfileUseCase getUserProfileUseCase;

  ConversationsHandler(
    this.cubit, {
    required this.listenConversationsUseCase,
    required this.getOlderConversationsUseCase,
    required this.searchConversationsByNameUseCase,
    required this.getUserProfileUseCase,
  });

  // رموز الإلغاء والاشتراكات
  CancelToken? listenCancelToken;
  CancelToken? paginationCancelToken;
  CancelToken? searchCancelToken;
  Timer? searchDebounceTimer;
  StreamSubscription? subscription;

  // مؤشرات التصفح وحالة البيانات
  bool hasMore = false;
  bool hasReceivedInitialSnapshot = false;
  int startRequestId = 0;
  ChatPaginationCursor? nextCursor;

  // خريطة طلبات جلب بيانات المستخدمين النشطة ومجموعة المعرفات الفاشلة
  final Map<String, CancelToken> participantRequests = {};
  final Set<String> failedParticipantIds = {};

  /// بدء الاستماع الحي لقائمة محادثات المستخدم الحالي
  Future<void> start() async {
    if (cubit.isClosed) return;

    searchDebounceTimer?.cancel();
    searchDebounceTimer = null;
    searchCancelToken?.cancel();
    searchCancelToken = null;

    final currentRequestId = ++startRequestId;
    listenCancelToken?.cancel();
    paginationCancelToken?.cancel();
    final prevSubscription = subscription;
    subscription = null;

    // نلغي أي طلبات قديمة ونرجع المؤشرات والقائمة لحالة فتح الصفحة لأول مرة.
    for (final cancelToken in participantRequests.values) {
      cancelToken.cancel();
    }
    participantRequests.clear();
    failedParticipantIds.clear();
    hasMore = false;
    hasReceivedInitialSnapshot = false;
    nextCursor = null;

    cubit.emit(
      cubit.state.copyWith(
        loadingState: Loading(),
        summariesById: const <String, ConversationSummaryEntity>{},
        participantsById: const <String, UserEntity>{},
        loadingParticipantIds: const <String>{},
        isLoadingMore: false,
        isSearchState: false,
        searchQuery: '',
        searchLoadingState: SuccessfulLoading(),
        searchedConversations: const [],
      ),
    );

    await prevSubscription?.cancel();
    if (cubit.isClosed || currentRequestId != startRequestId) return;

    if (AppConstants.user == null) {
      cubit.emit(
        cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          isLoadingMore: false,
        ),
      );
      return;
    }

    final userId = AppConstants.user?.id;
    if (userId == null || userId.isEmpty) {
      cubit.emit(
        cubit.state.copyWith(
          loadingState: const FailureLoading('User is not authenticated'),
          isLoadingMore: false,
        ),
      );
      return;
    }

    final cancelToken = CancelToken();
    listenCancelToken = cancelToken;

    final result = await listenConversationsUseCase.call(
      userId: userId,
      cancelToken: cancelToken,
    );

    if (cubit.isClosed ||
        cancelToken.isCancelled ||
        currentRequestId != startRequestId) {
      return;
    }

    result.fold(
      (failure) {
        cubit.emit(
          cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
        );
      },
      (stream) {
        subscription = stream.listen(
          (eitherSnapshot) {
            if (cubit.isClosed ||
                cancelToken.isCancelled ||
                currentRequestId != startRequestId) {
              return;
            }
            eitherSnapshot.fold((failure) {
              cubit.emit(
                cubit.state.copyWith(
                  loadingState: FailureLoading(failure.message),
                ),
              );
            }, handleConversationsSnapshot);
          },
          onError: (Object error, StackTrace stackTrace) {
            if (cubit.isClosed ||
                cancelToken.isCancelled ||
                currentRequestId != startRequestId) {
              return;
            }
            cubit.emit(
              cubit.state.copyWith(
                loadingState: FailureLoading(
                  FailureMapper.fromObject(error, stackTrace).message,
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// معالجة لقطة البيانات القادمة من الاستريم ودمجها مع المحادثات الحالية
  void handleConversationsSnapshot(Map<String, dynamic> snapshot) {
    final snapshotSummaries = <String, ConversationSummaryEntity>{};

    for (final entry in snapshot.entries) {
      final value = entry.value;
      if (value is Map) {
        try {
          snapshotSummaries[entry.key] = ConversationSummaryModel.fromJson(
            id: entry.key,
            json: Map<String, dynamic>.from(value),
          );
        } catch (_) {
          // تجاوز أي سجل غير صالح للاستمرار دون تعطيل باقي القائمة
        }
      }
    }

    // دمج النتائج الجديدة مع المحادثات المحملة مسبقاً للحفاظ على الصفحات القديمة
    final summaries = Map<String, ConversationSummaryEntity>.from(
      cubit.state.summariesById,
    )..addAll(snapshotSummaries);

    final sortedSummaries = summaries.values.toList()
      ..sort((a, b) => b.lastActivityAt.compareTo(a.lastActivityAt));
    final oldest = sortedSummaries.isEmpty ? null : sortedSummaries.last;

    hasMore = hasReceivedInitialSnapshot
        ? hasMore
        : snapshot.length >= pageSize;
    hasReceivedInitialSnapshot = true;
    nextCursor = oldest == null
        ? null
        : ChatPaginationCursor(
            timestamp: oldest.lastActivityAt,
            key: oldest.id,
          );

    cubit.emit(
      cubit.state.copyWith(
        summariesById: summaries,
        loadingState: SuccessfulLoading(),
      ),
    );

    // جلب ملفات تعريف المشاركين الجدد إن لم تكن متوفرة
    ensureParticipantProfiles(summaries.values);
  }

  /// تحميل دفعة أقدم من المحادثات السابقة عند التمرير لأسفل
  Future<void> loadOlderConversations() async {
    if (cubit.isClosed ||
        cubit.state.loadingState is Loading ||
        cubit.state.isLoadingMore ||
        !hasMore) {
      return;
    }

    final userId = AppConstants.user?.id;
    final cursor = nextCursor;
    if (userId == null || cursor == null) return;

    cubit.emit(cubit.state.copyWith(isLoadingMore: true));

    paginationCancelToken?.cancel();
    final cancelToken = CancelToken();
    paginationCancelToken = cancelToken;

    try {
      final result = await getOlderConversationsUseCase.call(
        userId: userId,
        cursor: cursor,
        cancelToken: cancelToken,
      );

      if (cubit.isClosed || cancelToken.isCancelled) return;

      result.fold(
        (failure) {
          cubit.emit(cubit.state.copyWith(isLoadingMore: false));
          showToast(text: failure.message, state: ToastStates.error);
        },
        (chatPage) {
          final updatedSummaries = Map<String, ConversationSummaryEntity>.from(
            cubit.state.summariesById,
          );
          for (final item in chatPage.items) {
            try {
              updatedSummaries[item.id] = ConversationSummaryModel.fromJson(
                id: item.id,
                json: item.data,
              );
            } catch (_) {
              // تجاوز أي عنصر غير صالح
            }
          }

          hasMore = chatPage.hasMore;
          nextCursor = chatPage.nextCursor;

          cubit.emit(
            cubit.state.copyWith(
              summariesById: updatedSummaries,
              isLoadingMore: false,
            ),
          );

          ensureParticipantProfiles(updatedSummaries.values);
        },
      );
    } catch (error, stackTrace) {
      if (cubit.isClosed || cancelToken.isCancelled) return;
      final message = FailureMapper.fromObject(error, stackTrace).message;
      cubit.emit(cubit.state.copyWith(isLoadingMore: false));
      showToast(text: message, state: ToastStates.error);
    }
  }

  /// التأكد من تحميل بيانات أطراف المحادثات (الاسم والصورة) في الخلفية
  void ensureParticipantProfiles(
    Iterable<ConversationSummaryEntity> summaries,
  ) {
    final accessToken = AppConstants.accessToken;
    if (accessToken == null || accessToken.isEmpty || cubit.isClosed) return;

    final participantIds = summaries
        .map((summary) => summary.otherUserId)
        .where(
          (id) =>
              id.isNotEmpty &&
              !cubit.state.participantsById.containsKey(id) &&
              !participantRequests.containsKey(id) &&
              !failedParticipantIds.contains(id),
        )
        .toSet();

    if (participantIds.isEmpty) return;

    cubit.emit(
      cubit.state.copyWith(
        loadingParticipantIds: {
          ...cubit.state.loadingParticipantIds,
          ...participantIds,
        },
      ),
    );

    for (final participantId in participantIds) {
      participantRequests[participantId] = CancelToken();
    }

    unawaited(
      loadParticipantProfiles(
        participantIds: participantIds.toList(),
        accessToken: accessToken,
      ),
    );
  }

  /// تحميل ملفات المشاركين على دفعات (5 في كل دفعة لتجنب الضغط على الشبكة)
  Future<void> loadParticipantProfiles({
    required List<String> participantIds,
    required String accessToken,
  }) async {
    const batchSize = 5;
    for (var start = 0; start < participantIds.length; start += batchSize) {
      final batch = participantIds.skip(start).take(batchSize);
      await Future.wait(
        batch.map((participantId) {
          final cancelToken = participantRequests[participantId];
          if (cancelToken == null || cancelToken.isCancelled) {
            return Future<void>.value();
          }
          return loadParticipantProfile(
            participantId: participantId,
            accessToken: accessToken,
            cancelToken: cancelToken,
          );
        }),
      );
    }
  }

  /// جلب ملف تعريف مشارك مفرد وحفظه في الـ State
  Future<void> loadParticipantProfile({
    required String participantId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    UserEntity? participant;
    try {
      final result = await getUserProfileUseCase.call(
        accessToken: accessToken,
        userId: participantId,
        cancelToken: cancelToken,
      );

      if (cubit.isClosed || cancelToken.isCancelled) return;

      if (result.isRight()) {
        participant = result.getOrElse(() => throw StateError('Missing user'));
      } else {
        failedParticipantIds.add(participantId);
      }
    } catch (_) {
      if (!cubit.isClosed && !cancelToken.isCancelled) {
        failedParticipantIds.add(participantId);
      }
    } finally {
      final isCurrentRequest = identical(
        participantRequests[participantId],
        cancelToken,
      );
      if (isCurrentRequest) participantRequests.remove(participantId);

      if (isCurrentRequest && !cubit.isClosed) {
        final participants = Map<String, UserEntity>.from(
          cubit.state.participantsById,
        );
        if (participant != null && !cancelToken.isCancelled) {
          participants[participantId] = participant;
        }

        final loadingIds = Set<String>.from(cubit.state.loadingParticipantIds)
          ..remove(participantId);

        cubit.emit(
          cubit.state.copyWith(
            participantsById: participants,
            loadingParticipantIds: loadingIds,
          ),
        );
      }
    }
  }

  void searchState() {
    if (!cubit.state.isSearchState) {
      cubit.emit(cubit.state.copyWith(isSearchState: true));
    }
  }

  void cancelSearchState() {
    if (cubit.isClosed) return;
    searchDebounceTimer?.cancel();
    searchDebounceTimer = null;
    searchCancelToken?.cancel();
    searchCancelToken = null;
    cubit.emit(
      cubit.state.copyWith(
        isSearchState: false,
        searchQuery: '',
        searchLoadingState: SuccessfulLoading(),
        searchedConversations: const [],
      ),
    );
  }

  void updateSearch(String query) {
    if (cubit.isClosed) return;

    searchDebounceTimer?.cancel();
    searchDebounceTimer = null;
    searchCancelToken?.cancel();
    searchCancelToken = null;

    final searchText = query.trim();
    cubit.emit(
      cubit.state.copyWith(
        searchQuery: query,
        searchLoadingState: searchText.isEmpty
            ? SuccessfulLoading()
            : Loading(),
        searchedConversations: const [],
      ),
    );
    if (searchText.isEmpty) return;

    final userId = AppConstants.user?.id;
    if (userId == null || userId.isEmpty) {
      cubit.emit(
        cubit.state.copyWith(
          searchLoadingState: const FailureLoading('User is not authenticated'),
        ),
      );
      return;
    }

    final cancelToken = CancelToken();
    searchCancelToken = cancelToken;
    searchDebounceTimer = Timer(const Duration(milliseconds: 250), () {
      unawaited(_searchConversations(userId, searchText, cancelToken));
    });
  }

  Future<void> _searchConversations(
    String userId,
    String searchText,
    CancelToken cancelToken,
  ) async {
    final result = await searchConversationsByNameUseCase.call(
      userId: userId,
      searchText: searchText,
      cancelToken: cancelToken,
    );
    if (cubit.isClosed || cancelToken.isCancelled) return;

    result.fold(
      (failure) => cubit.emit(
        cubit.state.copyWith(
          searchLoadingState: FailureLoading(failure.message),
          searchedConversations: const [],
        ),
      ),
      (results) => cubit.emit(
        cubit.state.copyWith(
          searchLoadingState: SuccessfulLoading(),
          searchedConversations: results,
        ),
      ),
    );
  }

  /// تنظيف الموارد وإلغاء جميع الطلبات عند إغلاق الشاشة
  Future<void> dispose() async {
    startRequestId++;
    searchDebounceTimer?.cancel();
    searchCancelToken?.cancel();
    listenCancelToken?.cancel();
    paginationCancelToken?.cancel();
    for (final cancelToken in participantRequests.values) {
      cancelToken.cancel();
    }
    participantRequests.clear();
    final prevSubscription = subscription;
    subscription = null;
    await prevSubscription?.cancel();
  }
}
