import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/features/search_products/presentation/views/search_toggleable_view.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_parameters.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_search_result_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_user_profile_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_conversation_summary_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_newer_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_massages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_presence_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/send_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/set_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/search_conversations_by_name_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_message_receipt_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/synchronize_conversation_clock_use_case.dart';
import 'package:shopping/user/features/conversations/services/conversation_clock.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_states.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/screen/conversations_screen.dart';
import 'package:shopping/user/features/conversations/presentation/screen/chat_screen.dart';
import 'package:shopping/user/features/conversations/presentation/screen/widgets/chat_connection_banner.dart';
import 'package:shopping/user/features/conversations/presentation/screen/widgets/chat_app_bar.dart';
import 'package:shopping/user/features/conversations/presentation/screen/widgets/chat_input_bar.dart';
import 'package:shopping/user/features/conversations/presentation/screen/widgets/conversation_item_card.dart';
import 'package:shopping/user/features/conversations/presentation/screen/widgets/conversations_empty_view.dart';
import 'package:shopping/user/features/conversations/presentation/screen/widgets/guest_conversations_view.dart';
import 'package:shopping/user/features/conversations/presentation/screen/widgets/message_bubble_widget.dart';
import 'package:shopping/user/features/conversations/presentation/screen/widgets/typing_indicator_bubble.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  UserEntity? previousUser;

  setUp(() {
    previousUser = AppConstants.user;
    AppConstants.user = _testUser('current-user');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
          MockStreamHandler.inline(onListen: (_, __) {}),
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          (_) async => true,
        );
  });

  tearDown(() {
    AppConstants.user = previousUser;
  });

  testWidgets('empty conversation state refreshes from its action', (
    tester,
  ) async {
    var refreshCount = 0;
    await tester.pumpWidget(
      _screen(ConversationsEmptyView(onRefresh: () => refreshCount++)),
    );

    expect(find.text('No conversations yet'), findsOneWidget);
    await tester.tap(find.text('Refresh'));

    expect(refreshCount, 1);
  });

  testWidgets(
    'conversation screen shows loading, retries failure, then refreshes empty state',
    (tester) async {
      final repository = _WidgetRepository()
        ..conversationsFailure = const UnknownFailure(
          message: 'Network failed',
        );
      final cubit = _createConversationsCubit(repository);
      addTearDown(() async {
        await cubit.close();
        await repository.close();
      });

      await tester.pumpWidget(_conversationsScreen(cubit));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await cubit.start();
      await tester.pumpAndSettle();
      expect(find.text('Network failed'), findsOneWidget);
      expect(repository.listenConversationsCalls, 1);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Network failed'), findsOneWidget);
      expect(repository.listenConversationsCalls, 2);

      repository.conversationsFailure = null;
      cubit.emit(cubit.state.copyWith(loadingState: SuccessfulLoading()));
      await tester.pumpAndSettle();
      expect(find.text('No conversations yet'), findsOneWidget);

      expect(AppConstants.user?.id, 'current-user');
      await tester.tap(find.text('Refresh'));
      expect(cubit.state.loadingState, isA<Loading>());
      await _pumpFrames(tester);
      expect(AppConstants.user?.id, 'current-user');
      expect(repository.listenConversationsCalls, 3);
      repository.emitConversationsSnapshot(const {});
      await tester.pumpAndSettle();
      expect(find.text('No conversations yet'), findsOneWidget);
    },
  );

  testWidgets('conversation screen switches to guest content without a user', (
    tester,
  ) async {
    AppConstants.user = null;
    final repository = _WidgetRepository();
    final cubit = _createConversationsCubit(repository);
    addTearDown(() async {
      await cubit.close();
      await repository.close();
    });

    await tester.pumpWidget(_conversationsScreen(cubit));

    expect(find.text('No data to show, please join us'), findsOneWidget);
    expect(repository.listenConversationsCalls, 0);
  });

  testWidgets(
    'conversation search retry and cancel restore the inbox cleanly',
    (tester) async {
      final repository = _WidgetRepository();
      final cubit = _createConversationsCubit(repository);
      addTearDown(() async {
        await cubit.close();
        await repository.close();
      });
      final inboxSummary = _summary(id: 'inbox-conversation');
      cubit.emit(
        cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          summariesById: {inboxSummary.id: inboxSummary},
        ),
      );
      await tester.pumpWidget(_conversationsScreen(cubit));
      await tester.pumpAndSettle();

      cubit.emit(
        cubit.state.copyWith(
          isSearchState: true,
          searchQuery: 'Alice',
          searchLoadingState: const FailureLoading('Search failed'),
        ),
      );
      expect(cubit.state.isSearchState, isTrue);
      expect(cubit.state.searchLoadingState, isA<FailureLoading>());
      await tester.pumpAndSettle();
      expect(find.text('Search failed'), findsOneWidget);
      expect(find.text('The latest message'), findsNothing);

      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();
      expect(cubit.state.searchLoadingState, isA<Loading>());

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(cubit.state.isSearchState, isFalse);
      expect(cubit.state.searchQuery, isEmpty);
      expect(cubit.state.searchLoadingState, isA<SuccessfulLoading>());
      expect(find.text('The latest message'), findsOneWidget);
    },
  );

  testWidgets('opening an inbox row passes the correct chat participants', (
    tester,
  ) async {
    final repository = _WidgetRepository();
    final cubit = _createConversationsCubit(repository);
    addTearDown(() async {
      await cubit.close();
      await repository.close();
    });
    final summary = _summary(
      id: 'route-conversation',
      otherUserId: 'route-participant',
    );
    final participant = _testUser(
      'route-participant',
      firstname: 'Alice',
      lastname: 'Route',
    );
    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        summariesById: {summary.id: summary},
        participantsById: {'route-participant': participant},
      ),
    );
    final router = GoRouter(
      initialLocation: '/inbox',
      routes: [
        GoRoute(
          path: '/inbox',
          builder: (context, state) => Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const ConversationsScreen(),
            ),
          ),
        ),
        GoRoute(
          path: Routes.chatDetailsScreen,
          builder: (context, state) {
            final parameters = state.extra! as ChatParameters;
            return Scaffold(
              body: Text(
                '${parameters.conversationId}|${parameters.otherUserId}|'
                '${parameters.otherUserName}|${parameters.otherUserImage}',
              ),
            );
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alice Route'));
    await tester.pumpAndSettle();

    expect(
      find.text('route-conversation|route-participant|Alice Route|null'),
      findsOneWidget,
    );
  });

  testWidgets('chat screen handles initial loading, failure, and empty chat', (
    tester,
  ) async {
    final cubit = _createChatCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(_chatScreen(cubit));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    cubit.emit(
      cubit.state.copyWith(
        loadingState: const FailureLoading('Messages could not load'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Messages could not load'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    cubit.emit(cubit.state.copyWith(loadingState: SuccessfulLoading()));
    await tester.pumpAndSettle();
    expect(find.text('Say hello to start the conversation 👋'), findsOneWidget);
    expect(find.byType(TypingIndicatorBubble), findsOneWidget);
  });

  testWidgets('chat retry restarts loading after an initial failure', (
    tester,
  ) async {
    final repository = _WidgetRepository();
    final cubit = _createChatCubit(repository);
    addTearDown(() async {
      await cubit.close();
      await repository.close();
    });
    cubit.emit(
      cubit.state.copyWith(
        loadingState: const FailureLoading('Messages could not load'),
      ),
    );

    await tester.pumpWidget(_chatScreen(cubit));
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(cubit.state.loadingState, isA<SuccessfulLoading>());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('chat preserves a loading snapshot and shortens fallback ids', (
    tester,
  ) async {
    final cubit = _createChatCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(_chatScreen(cubit));
    final messages = _messagePage(1);
    cubit.emit(
      cubit.state.copyWith(messages: messages, otherUserId: '1234567890'),
    );
    await tester.pump();

    expect(find.text('User: 12345678'), findsOneWidget);
    expect(find.text('body-0'), findsOneWidget);

    cubit.emit(cubit.state.copyWith(loadingState: SuccessfulLoading()));
    await tester.pumpAndSettle();
    expect(find.text('body-0'), findsOneWidget);
  });

  testWidgets('chat resets its timeline when a fresh start clears messages', (
    tester,
  ) async {
    final cubit = _createChatCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(_chatScreen(cubit));
    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        messages: _messagePage(30),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('body-29'), findsOneWidget);

    cubit.emit(ChatStates.initial(conversationId: 'widget-test'));
    expect(cubit.state.messages, isEmpty);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('body-29'), findsNothing);

    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        messages: [_incomingMessage(50)],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('incoming-body-50'), findsOneWidget);
    expect(find.text('body-29'), findsNothing);
    expect(_chatPosition(tester).extentAfter, lessThanOrEqualTo(1));
  });

  testWidgets('chat follows a new incoming message only from the latest edge', (
    tester,
  ) async {
    final cubit = _createChatCubit();
    addTearDown(cubit.close);
    final initialMessages = _messagePage(35);
    await tester.pumpWidget(_chatScreen(cubit));
    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        messages: initialMessages,
      ),
    );
    await tester.pumpAndSettle();
    final position = _chatPosition(tester);
    expect(position.extentAfter, lessThanOrEqualTo(1));

    cubit.emit(
      cubit.state.copyWith(
        messages: [...initialMessages, _incomingMessage(35)],
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(position.extentAfter, lessThanOrEqualTo(1));
    expect(find.text('incoming-body-35'), findsOneWidget);
  });

  testWidgets('sending a chat message moves the reader to the latest edge', (
    tester,
  ) async {
    final repository = _WidgetRepository();
    final cubit = _createChatCubit(repository);
    addTearDown(() async {
      await cubit.close();
      await repository.close();
    });
    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        messages: _messagePage(35),
      ),
    );

    await tester.pumpWidget(_chatScreen(cubit));
    await tester.pumpAndSettle();
    final position = _chatPosition(tester);
    position.jumpTo(position.minScrollExtent);
    await tester.pump();
    expect(position.extentAfter, greaterThan(100));

    await tester.enterText(find.byType(TextField), 'send from the middle');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    await _pumpFrames(tester);

    expect(repository.sendMessageCalls, 1);
    expect(cubit.state.messages.last.content, 'send from the middle');
    expect(_chatPosition(tester).extentAfter, lessThanOrEqualTo(1));
  });

  testWidgets('keyboard send action submits the message', (tester) async {
    final repository = _WidgetRepository();
    final cubit = _createChatCubit(repository);
    addTearDown(() async {
      await cubit.close();
      await repository.close();
    });
    cubit.emit(cubit.state.copyWith(loadingState: SuccessfulLoading()));

    await tester.pumpWidget(_chatScreen(cubit));
    await tester.enterText(find.byType(TextField), 'send from keyboard');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(repository.sendMessageCalls, 1);
    expect(cubit.state.messages.single.content, 'send from keyboard');
    expect(find.text('send from keyboard'), findsOneWidget);
  });

  testWidgets('retry from a failed outgoing bubble sends that message again', (
    tester,
  ) async {
    final repository = _WidgetRepository();
    final cubit = _createChatCubit(repository);
    addTearDown(() async {
      await cubit.close();
      await repository.close();
    });
    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        messages: [_message(isFailed: true)],
      ),
    );

    await tester.pumpWidget(_chatScreen(cubit));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Retry sending'));
    await tester.pumpAndSettle();
    await _pumpFrames(tester);

    expect(repository.sendMessageCalls, 1);
    expect(cubit.state.messages.single.isFailed, isFalse);
    expect(cubit.state.messages.single.isPending, isFalse);
  });

  testWidgets('chat receipt visibility follows app pause and resume', (
    tester,
  ) async {
    final cubit = _createChatCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(_chatScreen(cubit));
    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        messages: _messagePage(20),
      ),
    );
    await tester.pumpAndSettle();
    expect(cubit.chatHandler.isViewingLatest, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(cubit.chatHandler.isViewingLatest, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(cubit.chatHandler.isViewingLatest, isTrue);
  });

  testWidgets(
    'chat scroll trigger paginates once until the reader moves away',
    (tester) async {
      final repository = _WidgetRepository();
      final cubit = _createChatCubit(repository);
      addTearDown(() async {
        await cubit.close();
        await repository.close();
      });
      final initialMessages = _messagePage(100);
      cubit
        ..emit(
          cubit.state.copyWith(
            loadingState: SuccessfulLoading(),
            messages: initialMessages,
          ),
        )
        ..chatHandler.hasMoreOwn = true
        ..chatHandler.ownCursor = const ChatPaginationCursor(
          timestamp: 100,
          key: 'cursor-100',
        );
      final firstPage = Completer<Either<Failure, ChatPage>>();
      repository.olderMessagePageCompleter = firstPage;

      await tester.pumpWidget(_chatScreen(cubit));
      await tester.pumpAndSettle();
      final position = _chatPosition(tester);
      position.jumpTo(position.minScrollExtent);
      await tester.pump();

      expect(repository.getMessagesPageCalls, 1);
      expect(cubit.state.isLoadingOlder, isTrue);
      position.jumpTo(position.minScrollExtent);
      await tester.pump();
      expect(repository.getMessagesPageCalls, 1);
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(cubit.state.isLoadingOlder, isTrue);

      firstPage.complete(
        const Right(
          ChatPage(
            items: [],
            nextCursor: ChatPaginationCursor(timestamp: 50, key: 'cursor-50'),
            hasMore: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(cubit.state.isLoadingOlder, isFalse);

      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      final secondPage = Completer<Either<Failure, ChatPage>>();
      repository.olderMessagePageCompleter = secondPage;
      position.jumpTo(position.minScrollExtent);
      await tester.pump();

      expect(repository.getMessagesPageCalls, 2);
      secondPage.complete(
        const Right(ChatPage(items: [], nextCursor: null, hasMore: false)),
      );
      await tester.pumpAndSettle();
      expect(cubit.state.isLoadingOlder, isFalse);
      // Fluttertoast keeps a five-second timer alive after pagination feedback.
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets('chat screen uses guest UI and a fallback conversation title', (
    tester,
  ) async {
    AppConstants.user = null;
    final cubit = _createChatCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(_chatScreen(cubit));

    expect(find.text('Chat #widget-test'), findsOneWidget);
    expect(find.text('No data to show, please join us'), findsOneWidget);

    cubit.emit(cubit.state.copyWith(otherUserId: 'peer'));
    await tester.pump();
    expect(find.text('User: peer'), findsOneWidget);
  });

  testWidgets('conversation card renders unread overflow and opens on tap', (
    tester,
  ) async {
    var openCount = 0;
    final summary = _summary(
      id: 'empty-peer',
      otherUserId: 'peer',
      lastActivityAt: 0,
      lastMessageContent: null,
      unreadCount: 120,
    );

    await tester.pumpWidget(
      _screen(ConversationItemCard(summary: summary, onTap: () => openCount++)),
    );

    expect(find.text('User: peer'), findsOneWidget);
    expect(find.text('No messages yet'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    await tester.tap(find.byType(InkWell));
    expect(openCount, 1);
  });

  testWidgets('conversation card falls back to the chat id without a peer id', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(
        ConversationItemCard(
          summary: _summary(id: 'empty-peer-conversation', otherUserId: ''),
          onTap: () {},
        ),
      ),
    );

    expect(find.text('Chat #empty-peer-conversation'), findsOneWidget);
  });

  testWidgets('conversation card shows profile loading without a fake name', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(
        ConversationItemCard(
          summary: _summary(),
          isUserLoading: true,
          onTap: () {},
        ),
      ),
    );

    expect(find.text('Loading profile…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets(
    'conversation card keeps its fallback avatar while loading image',
    (tester) async {
      await tester.pumpWidget(
        _screen(
          ConversationItemCard(
            summary: _summary(otherUserId: 'participant'),
            otherUserName: ' Alice Example ',
            otherUserImage: 'https://images.invalid/profile.jpg',
            isOtherUserTyping: true,
            onTap: () {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Alice Example'), findsOneWidget);
      expect(find.text('Typing...'), findsOneWidget);
      expect(find.byType(CachedNetworkImage), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
    },
  );

  testWidgets('chat app bar prioritizes typing and formats presence states', (
    tester,
  ) async {
    ChatAppBar appBar({
      bool online = false,
      bool typing = false,
      int? lastSeenAt,
      bool connected = true,
    }) => ChatAppBar(
      title: 'Alice',
      isOtherUserOnline: online,
      isOtherUserTyping: typing,
      lastSeenAt: lastSeenAt,
      isPresenceConnected: connected,
    );

    await tester.pumpWidget(_appBarScreen(appBar(online: true, typing: true)));
    expect(find.text('Typing...'), findsOneWidget);

    await tester.pumpWidget(_appBarScreen(appBar(online: true)));
    expect(find.text('Online'), findsOneWidget);

    await tester.pumpWidget(
      _appBarScreen(
        appBar(
          lastSeenAt: DateTime.now()
              .subtract(const Duration(minutes: 4))
              .millisecondsSinceEpoch,
        ),
      ),
    );
    expect(find.text('Last seen 4m ago'), findsOneWidget);

    await tester.pumpWidget(
      _appBarScreen(
        appBar(
          lastSeenAt: DateTime.now()
              .subtract(const Duration(hours: 3))
              .millisecondsSinceEpoch,
        ),
      ),
    );
    expect(find.text('Last seen 3h ago'), findsOneWidget);

    final oldDate = DateTime.now().subtract(const Duration(days: 3));
    await tester.pumpWidget(
      _appBarScreen(appBar(lastSeenAt: oldDate.millisecondsSinceEpoch)),
    );
    expect(
      find.text('Last seen ${oldDate.day}/${oldDate.month}'),
      findsOneWidget,
    );

    await tester.pumpWidget(_appBarScreen(appBar(connected: false)));
    expect(find.text('Connecting...'), findsOneWidget);

    await tester.pumpWidget(
      _appBarScreen(
        appBar(
          lastSeenAt: DateTime.now()
              .subtract(const Duration(minutes: 4))
              .millisecondsSinceEpoch,
        ),
      ),
    );
    expect(find.text('Last seen 4m ago'), findsOneWidget);
    await tester.pump(const Duration(minutes: 1));
    expect(find.textContaining('Last seen '), findsOneWidget);

    await tester.pumpWidget(_appBarScreen(appBar(connected: true)));
    expect(find.text('Offline'), findsOneWidget);
  });

  testWidgets('chat app bar back button returns to the previous route', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/inbox',
      routes: [
        GoRoute(
          path: '/inbox',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/chat'),
              child: const Text('Open chat'),
            ),
          ),
        ),
        GoRoute(
          path: '/chat',
          builder: (context, state) => Scaffold(
            appBar: const ChatAppBar(
              title: 'Alice',
              isOtherUserOnline: false,
              isOtherUserTyping: false,
              lastSeenAt: null,
              isPresenceConnected: true,
            ),
            body: const Text('Chat route'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.tap(find.text('Open chat'));
    await tester.pumpAndSettle();
    expect(find.text('Chat route'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Open chat'), findsOneWidget);
  });

  testWidgets('chat app bar uses its avatar fallback while image loads', (
    tester,
  ) async {
    await tester.pumpWidget(
      _appBarScreen(
        const ChatAppBar(
          title: 'Zed',
          imageUrl: 'https://images.invalid/profile.jpg',
          isOtherUserOnline: false,
          isOtherUserTyping: false,
          lastSeenAt: null,
          isPresenceConnected: false,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CachedNetworkImage), findsOneWidget);
    expect(find.text('Z'), findsOneWidget);
    expect(find.text('Connecting...'), findsOneWidget);
  });

  testWidgets('conversation pagination loads once and settles its footer', (
    tester,
  ) async {
    final repository = _WidgetRepository();
    final cubit = _createConversationsCubit(repository);
    addTearDown(() async {
      await cubit.close();
      await repository.close();
    });
    final summaries = List.generate(20, (index) {
      final summary = _summary(
        id: 'conversation-$index',
        lastActivityAt: 1000 - index,
      );
      return MapEntry(summary.id, summary);
    });
    cubit
      ..emit(
        cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          summariesById: Map.fromEntries(summaries),
        ),
      )
      ..handler.hasMore = true
      ..handler.nextCursor = const ChatPaginationCursor(
        timestamp: 900,
        key: 'conversation-19',
      );
    final pageCompleter = Completer<Either<Failure, ChatPage>>();
    repository.olderPageCompleter = pageCompleter;

    await tester.pumpWidget(_conversationsScreen(cubit));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pump();

    expect(repository.getOlderConversationsCalls, 1);
    expect(cubit.state.isLoadingMore, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await cubit.loadOlderConversations();
    expect(repository.getOlderConversationsCalls, 1);

    pageCompleter.complete(
      const Right(ChatPage(items: [], nextCursor: null, hasMore: false)),
    );
    await tester.pumpAndSettle();
    expect(cubit.state.isLoadingMore, isFalse);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('failed inbox pagination releases its loading state', (
    tester,
  ) async {
    final repository = _WidgetRepository();
    final cubit = _createConversationsCubit(repository);
    addTearDown(() async {
      await cubit.close();
      await repository.close();
    });
    final summary = _summary(id: 'existing-conversation');
    cubit
      ..emit(
        cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          summariesById: {summary.id: summary},
        ),
      )
      ..handler.hasMore = true
      ..handler.nextCursor = const ChatPaginationCursor(
        timestamp: 100,
        key: 'existing-conversation',
      );
    final failedPage = Completer<Either<Failure, ChatPage>>();
    repository.olderPageCompleter = failedPage;

    await tester.pumpWidget(_conversationsScreen(cubit));
    await tester.pumpAndSettle();
    final failedLoad = cubit.loadOlderConversations();
    await tester.pump();
    failedPage.complete(const Left(UnknownFailure(message: 'offline')));
    await failedLoad;
    await tester.pump();

    expect(cubit.state.isLoadingMore, isFalse);
    expect(cubit.state.summariesById.keys, {summary.id});

    repository.olderPageCompleter = null;
    repository.olderPageError = StateError('request crashed');
    await cubit.loadOlderConversations();
    await tester.pump();
    expect(cubit.state.isLoadingMore, isFalse);
    expect(cubit.state.summariesById.keys, {summary.id});
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('guest conversation action opens registration', (tester) async {
    final router = GoRouter(
      initialLocation: '/guest',
      routes: [
        GoRoute(
          path: '/guest',
          builder: (_, _) => const Scaffold(body: GuestConversationsView()),
        ),
        GoRoute(
          path: AuthenticationRoutePaths.registerScreen,
          builder: (_, state) =>
              Scaffold(body: Text('registration extra: ${state.extra}')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No data to show, please join us'), findsOneWidget);
    await tester.tap(find.text('Join us'));
    await tester.pumpAndSettle();

    expect(find.text('registration extra: true'), findsOneWidget);
  });

  testWidgets('chat composer trims, sends once, and clears the field', (
    tester,
  ) async {
    final sentMessages = <String>[];
    final changedValues = <String>[];
    await tester.pumpWidget(
      _screen(
        ChatInputBar(onSend: sentMessages.add, onChanged: changedValues.add),
      ),
    );

    await tester.enterText(find.byType(TextField), '  hello  ');
    expect(changedValues, ['  hello  ']);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(sentMessages, ['hello']);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  testWidgets('chat composer ignores an empty or whitespace-only message', (
    tester,
  ) async {
    final sentMessages = <String>[];
    await tester.pumpWidget(_screen(ChatInputBar(onSend: sentMessages.add)));

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(sentMessages, isEmpty);
  });

  testWidgets(
    'failed outgoing bubbles expose retry and pending bubbles expose progress',
    (tester) async {
      var retryCount = 0;
      final failedMessage = _message(isFailed: true);
      await tester.pumpWidget(
        _screen(
          MessageBubbleWidget(
            message: failedMessage,
            onRetry: () => retryCount++,
          ),
        ),
      );

      expect(find.byTooltip('Retry sending'), findsOneWidget);
      await tester.tap(find.byTooltip('Retry sending'));
      expect(retryCount, 1);

      await tester.pumpWidget(
        _screen(MessageBubbleWidget(message: _message(isPending: true))),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    },
  );

  testWidgets(
    'typing bubble appears only while the other participant is typing',
    (tester) async {
      final cubit = _createChatCubit();
      addTearDown(cubit.close);
      await tester.pumpWidget(
        _screen(
          BlocProvider.value(
            value: cubit,
            child: const Scaffold(body: TypingIndicatorBubble()),
          ),
        ),
      );

      expect(find.byType(Opacity), findsNothing);

      cubit.emit(cubit.state.copyWith(isOtherUserTyping: true));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(Opacity), findsNWidgets(3));

      cubit.emit(cubit.state.copyWith(isOtherUserTyping: false));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(Opacity), findsNothing);
    },
  );

  testWidgets(
    'connection banner stays hidden on first connect and shows retry after disconnect',
    (tester) async {
      final cubit = _createChatCubit();
      addTearDown(cubit.close);
      await tester.pumpWidget(
        _screen(
          BlocProvider.value(
            value: cubit,
            child: const Scaffold(body: ChatConnectionBanner()),
          ),
        ),
      );

      expect(find.text('Connecting...'), findsNothing);

      cubit.emit(
        cubit.state.copyWith(
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Waiting for network...'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    },
  );

  testWidgets(
    'connection banner shows recovery briefly and cancels stale hide',
    (tester) async {
      final cubit = _createChatCubit();
      addTearDown(cubit.close);
      await tester.pumpWidget(
        _screen(
          BlocProvider.value(
            value: cubit,
            child: const Scaffold(body: ChatConnectionBanner()),
          ),
        ),
      );

      cubit.emit(
        cubit.state.copyWith(
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Waiting for network...'), findsOneWidget);

      cubit.emit(
        cubit.state.copyWith(connectionStatus: ChatConnectionStatus.connecting),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Connecting...'), findsOneWidget);

      cubit.emit(
        cubit.state.copyWith(connectionStatus: ChatConnectionStatus.connected),
      );
      await tester.pumpAndSettle();
      expect(find.text('Connected'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1700));
      cubit.emit(
        cubit.state.copyWith(
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Waiting for network...'), findsOneWidget);
      expect(find.text('Connected'), findsNothing);
    },
  );

  testWidgets(
    'generic conversation search shows vertical online results and cancels cleanly',
    (tester) async {
      final controller = TextEditingController(text: 'Alice');
      addTearDown(controller.dispose);
      var cancelCount = 0;
      final changedQueries = <String>[];

      await tester.pumpWidget(
        _screen(
          SearchProductBuilder<String>(
            onCancelPressed: () => cancelCount++,
            isSearchState: true,
            controller: controller,
            onQueryChanged: changedQueries.add,
            query: 'Alice',
            hintText: 'Search by name',
            emptyHintText: 'Type a name',
            notFoundHintText: 'No conversations found',
            results: const ['Alice A', 'Alice B'],
            resultsLayout: SearchResultsLayout.verticalList,
            itemBuilder: (context, result) => Text(result),
            child: const Text('Inbox'),
          ),
        ),
      );

      expect(find.text('Alice A'), findsOneWidget);
      expect(find.text('Alice B'), findsOneWidget);
      expect(find.text('Search by name'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(cancelCount, 1);
      expect(changedQueries, ['']);
      expect(controller.text, isEmpty);
    },
  );

  testWidgets(
    'generic search distinguishes empty, no results, loading, and errors',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      Widget search({
        required String query,
        List<String> results = const [],
        bool isLoading = false,
        String? failureMessage,
      }) => _screen(
        SearchProductBuilder<String>(
          onCancelPressed: () {},
          isSearchState: true,
          controller: controller,
          onQueryChanged: (_) {},
          query: query,
          hintText: 'Search by name',
          emptyHintText: 'Type a name',
          notFoundHintText: 'No conversations found',
          results: results,
          resultsLayout: SearchResultsLayout.verticalList,
          isLoading: isLoading,
          failureMessage: failureMessage,
          onRetry: () {},
          itemBuilder: (context, result) => Text(result),
          child: const Text('Inbox'),
        ),
      );

      await tester.pumpWidget(search(query: ''));
      expect(find.text('Type a name'), findsOneWidget);

      await tester.pumpWidget(search(query: 'missing'));
      expect(find.text('No conversations found'), findsOneWidget);

      await tester.pumpWidget(search(query: 'loading', isLoading: true));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpWidget(
        search(query: 'failure', failureMessage: 'Search failed'),
      );
      expect(find.text('Search failed'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    },
  );

  testWidgets('chat opens at the latest message after the first page loads', (
    tester,
  ) async {
    final cubit = _createChatCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(_chatScreen(cubit));
    await tester.pump();

    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        messages: _messagePage(100),
      ),
    );
    await tester.pumpAndSettle();

    final position = tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    expect(position.extentAfter, lessThanOrEqualTo(1));
    expect(find.text('body-99'), findsOneWidget);
    expect(find.text('body-0'), findsNothing);
  });

  testWidgets(
    'receiving a message while reading history keeps the scroll fixed',
    (tester) async {
      final cubit = _createChatCubit();
      addTearDown(cubit.close);
      final initialMessages = _messagePage(100);
      cubit.emit(
        cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          messages: initialMessages,
        ),
      );

      await tester.pumpWidget(_chatScreen(cubit));
      await tester.pumpAndSettle();

      final position = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      position.jumpTo(position.minScrollExtent / 2);
      await tester.pump();
      final historyOffset = position.pixels;
      expect(position.extentBefore, greaterThan(100));

      cubit.emit(
        cubit.state.copyWith(
          messages: [...initialMessages, _messageWithId(100)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(position.pixels, historyOffset);
    },
  );

  testWidgets(
    'prepending a page keeps the same message at the same viewport spot',
    (tester) async {
      final cubit = _createChatCubit();
      addTearDown(cubit.close);
      final initialMessages = _messagePage(100);
      cubit.emit(
        cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          messages: initialMessages,
        ),
      );

      await tester.pumpWidget(_chatScreen(cubit));
      await tester.pumpAndSettle();

      final position = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      position.jumpTo(position.minScrollExtent / 2);
      await tester.pump();

      final anchor = find.byKey(
        const ValueKey<String>('current-user/message-50'),
      );
      expect(anchor, findsOneWidget);
      final anchorTopBefore = tester.getTopLeft(anchor).dy;
      final offsetBefore = position.pixels;

      cubit.emit(
        cubit.state.copyWith(
          messages: [
            ...List.generate(50, _olderMessageWithId),
            ...initialMessages,
          ],
          isLoadingOlder: false,
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      expect(position.pixels, offsetBefore);
      expect(tester.getTopLeft(anchor).dy, closeTo(anchorTopBefore, 1));
    },
  );

  testWidgets('pagination loading indicator is centered above the timeline', (
    tester,
  ) async {
    final cubit = _createChatCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(_chatScreen(cubit));
    await tester.pump();

    final initialIndicator = find.byType(CircularProgressIndicator);
    expect(initialIndicator, findsOneWidget);
    expect(tester.getRect(initialIndicator).center.dy, greaterThan(180));

    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        messages: _messagePage(30),
        isLoadingOlder: true,
      ),
    );
    await tester.pump();

    final indicator = find.byType(CircularProgressIndicator);
    expect(indicator, findsOneWidget);
    final indicatorRect = tester.getRect(indicator);
    expect(
      indicatorRect.center.dx,
      closeTo(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
        1,
      ),
    );
    expect(indicatorRect.top, lessThan(120));
  });

  testWidgets('sending from history scrolls to the latest message', (
    tester,
  ) async {
    final cubit = _createChatCubit();
    addTearDown(cubit.close);
    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        messages: _messagePage(100),
      ),
    );

    await tester.pumpWidget(_chatScreen(cubit));
    await tester.pumpAndSettle();

    final position = tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    position.jumpTo(position.minScrollExtent / 2);
    await tester.pump();
    expect(position.extentBefore, greaterThan(100));

    await tester.enterText(find.byType(TextField), 'new message');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('new message'), findsOneWidget);
    expect(position.extentAfter, lessThanOrEqualTo(1));
  });

  testWidgets(
    'opening the keyboard follows the latest message when any part is visible',
    (tester) async {
      final cubit = _createChatCubit();
      addTearDown(cubit.close);
      cubit.emit(
        cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          messages: _messagePage(20),
        ),
      );

      await tester.pumpWidget(_chatScreen(cubit));
      await tester.pumpAndSettle();

      final position = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      final latestMessage = find.byKey(
        const ValueKey<String>('current-user/message-19'),
      );
      final composer = find.byType(ChatInputBar);
      expect(latestMessage, findsOneWidget);

      bool latestMessageIsPartlyCoveredByComposer() {
        final latestRect = tester.getRect(latestMessage);
        final composerRect = tester.getRect(composer);
        return latestRect.top < composerRect.top &&
            latestRect.bottom > composerRect.top;
      }

      final latestRect = tester.getRect(latestMessage);
      final composerRect = tester.getRect(composer);
      if (latestRect.bottom <= composerRect.top) {
        final adjustment = composerRect.top - latestRect.bottom + 2;
        position.jumpTo(
          (position.pixels - adjustment)
              .clamp(position.minScrollExtent, position.maxScrollExtent)
              .toDouble(),
        );
        await tester.pump();
      }
      expect(latestMessageIsPartlyCoveredByComposer(), isTrue);

      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final latestAfterKeyboard = tester.getRect(latestMessage);
      final composerAfterKeyboard = tester.getRect(composer);
      expect(
        latestAfterKeyboard.bottom,
        lessThanOrEqualTo(composerAfterKeyboard.top + 1),
      );

      final offsetWithKeyboardOpen = position.pixels;
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(position.pixels, closeTo(offsetWithKeyboardOpen, 1));
    },
  );

  testWidgets(
    'conversation list shows participant, typing freshness, and online search results',
    (tester) async {
      final repository = _WidgetRepository();
      final cubit = _createConversationsCubit(repository);
      addTearDown(() async {
        await cubit.close();
        await repository.close();
      });
      final summary = _summary();
      final participant = _testUser(
        'other-user',
        firstname: 'Alice',
        lastname: 'Example',
      );
      cubit.emit(
        cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          summariesById: {summary.id: summary},
          participantsById: {'other-user': participant},
        ),
      );

      await tester.pumpWidget(_conversationsScreen(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Alice Example'), findsOneWidget);
      expect(find.text('The latest message'), findsOneWidget);

      repository.emitTypingSnapshot({
        'other-user': {'lastTypingAt': DateTime.now().millisecondsSinceEpoch},
      });
      await tester.pump();
      expect(find.text('Typing...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1900));
      expect(find.text('Typing...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Typing...'), findsNothing);
      expect(find.text('The latest message'), findsOneWidget);

      repository.emitTypingSnapshot({
        'other-user': {'lastTypingAt': DateTime.now().millisecondsSinceEpoch},
      });
      await tester.pump();
      expect(find.text('Typing...'), findsOneWidget);

      repository.emitTypingSnapshot({
        'other-user': {
          'lastTypingAt': DateTime.now()
              .subtract(const Duration(seconds: 5))
              .millisecondsSinceEpoch,
        },
      });
      await tester.pump();
      expect(find.text('Typing...'), findsNothing);

      repository.emitTypingSnapshot({
        'other-user': {'lastTypingAt': DateTime.now().millisecondsSinceEpoch},
      });
      await tester.pump();
      expect(find.text('Typing...'), findsOneWidget);

      repository.typingSnapshots.addError(StateError('typing stream failed'));
      await tester.pump();
      expect(find.text('Typing...'), findsNothing);

      repository.emitTypingSnapshot({
        'other-user': {'lastTypingAt': 'not-a-timestamp'},
      });
      await tester.pump();
      expect(find.text('Typing...'), findsNothing);

      cubit.emit(
        cubit.state.copyWith(
          isSearchState: true,
          searchQuery: 'Alice',
          searchLoadingState: SuccessfulLoading(),
          searchedConversations: [
            ConversationSearchResultEntity(
              summary: summary,
              participant: participant,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Alice Example'), findsOneWidget);
      expect(find.text('The latest message'), findsOneWidget);
    },
  );

  testWidgets('conversation typing subscription is canceled on disposal', (
    tester,
  ) async {
    final repository = _WidgetRepository();
    final cubit = _createConversationsCubit(repository);
    addTearDown(() async {
      await cubit.close();
      await repository.close();
    });
    final firstSummary = _summary();
    cubit.emit(
      cubit.state.copyWith(
        loadingState: SuccessfulLoading(),
        summariesById: {firstSummary.id: firstSummary},
      ),
    );

    await tester.pumpWidget(_conversationsScreen(cubit));
    await tester.pumpAndSettle();
    expect(repository.typingCancelTokens, hasLength(1));

    repository.emitTypingSnapshot({
      'other-user': {'lastTypingAt': DateTime.now().millisecondsSinceEpoch},
    });
    await tester.pump();
    expect(find.text('Typing...'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(repository.typingCancelTokens, hasLength(1));
    expect(repository.typingCancelTokens.single.isCancelled, isTrue);
  });

  testWidgets(
    'reused conversation row listens only to its current participant',
    (tester) async {
      final repository = _WidgetRepository();
      final cubit = _createConversationsCubit(repository);
      addTearDown(() async {
        await cubit.close();
        await repository.close();
      });
      final initialSummary = _summary(
        id: 'same-conversation',
        otherUserId: 'old-peer',
      );
      cubit.emit(
        cubit.state.copyWith(
          loadingState: SuccessfulLoading(),
          summariesById: {initialSummary.id: initialSummary},
        ),
      );

      await tester.pumpWidget(_conversationsScreen(cubit));
      await tester.pumpAndSettle();
      expect(repository.typingCancelTokens, hasLength(1));

      final updatedSummary = _summary(
        id: initialSummary.id,
        otherUserId: 'new-peer',
      );
      cubit.emit(
        cubit.state.copyWith(
          summariesById: {updatedSummary.id: updatedSummary},
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();

      expect(cubit.state.summariesById.values.single.otherUserId, 'new-peer');
      expect(find.text('User: new-peer'), findsOneWidget);
      expect(repository.typingCancelTokens, hasLength(2));
      expect(repository.typingCancelTokens.first.isCancelled, isTrue);
      repository.emitTypingSnapshot({
        'old-peer': {'lastTypingAt': DateTime.now().millisecondsSinceEpoch},
      });
      await tester.pump();
      expect(find.text('Typing...'), findsNothing);

      repository.emitTypingSnapshot({
        'new-peer': {'lastTypingAt': DateTime.now().millisecondsSinceEpoch},
      });
      await tester.pump();
      expect(find.text('Typing...'), findsOneWidget);
    },
  );
}

Widget _screen(Widget child) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(home: Scaffold(body: child)),
);

Widget _appBarScreen(ChatAppBar appBar) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    home: Scaffold(appBar: appBar, body: const SizedBox.expand()),
  ),
);

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 5; frame++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

Widget _chatScreen(ChatCubit cubit) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    home: BlocProvider.value(value: cubit, child: const ChatScreen()),
  ),
);

Widget _conversationsScreen(ConversationsCubit cubit) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    home: Scaffold(
      body: BlocProvider.value(
        value: cubit,
        child: const ConversationsScreen(),
      ),
    ),
  ),
);

ConversationsCubit _createConversationsCubit(_WidgetRepository repository) =>
    ConversationsCubit(
      listenConversationsUseCase: ListenConversationsUseCase(
        repositoryAbstraction: repository,
      ),
      listenTypingUseCase: ListenTypingUseCase(repository: repository),
      getOlderConversationsUseCase: GetOlderConversationsUseCase(
        repositoryAbstraction: repository,
      ),
      searchConversationsByNameUseCase: SearchConversationsByNameUseCase(
        repository: repository,
      ),
      getUserProfileUseCase: GetUserProfileUseCase(
        repositoryAbstraction: _WidgetUserDataRepository(),
      ),
    );

List<MessageEntity> _messagePage(int count) =>
    List.generate(count, _messageWithId);

ScrollPosition _chatPosition(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).first).position;

MessageEntity _incomingMessage(int index) {
  final timestamp = DateTime(2026, 10, 31, 12).add(Duration(seconds: index));
  return MessageEntity(
    id: 'incoming-message-$index',
    content: 'incoming-body-$index',
    type: MessageType.text,
    senderId: 'other-user',
    createdAt: timestamp,
    postedAt: timestamp,
    deliveredAt: timestamp,
    isSeen: false,
  );
}

MessageEntity _messageWithId(int index) {
  final timestamp = DateTime(2026, 10, 31, 12).add(Duration(seconds: index));
  return MessageEntity(
    id: 'message-$index',
    content: 'body-$index',
    type: MessageType.text,
    senderId: 'current-user',
    createdAt: timestamp,
    postedAt: timestamp,
    deliveredAt: timestamp,
    isSeen: false,
  );
}

MessageEntity _olderMessageWithId(int index) {
  final timestamp = DateTime(
    2026,
    10,
    31,
    11,
    59,
  ).add(Duration(seconds: index));
  return MessageEntity(
    id: 'older-$index',
    content: 'older-$index',
    type: MessageType.text,
    senderId: 'current-user',
    createdAt: timestamp,
    postedAt: timestamp,
    deliveredAt: timestamp,
    isSeen: false,
  );
}

MessageEntity _message({bool isPending = false, bool isFailed = false}) {
  final now = DateTime(2026, 10, 31, 12);
  return MessageEntity(
    id: 'message',
    content: 'message body',
    type: MessageType.text,
    senderId: 'current-user',
    createdAt: now,
    postedAt: now,
    deliveredAt: null,
    isSeen: false,
    isPending: isPending,
    isFailed: isFailed,
  );
}

UserEntity _testUser(
  String id, {
  String firstname = 'Test',
  String lastname = 'User',
}) => UserEntity(
  firstname: firstname,
  lastname: lastname,
  phone: '',
  email: '',
  lat: null,
  lng: null,
  id: id,
  writtenLocation: '',
  image: null,
  pin: null,
  countryKey: '',
  countryCode: '',
);

ConversationSummaryEntity _summary({
  String id = 'conversation-id',
  String otherUserId = 'other-user',
  int? lastActivityAt,
  String? lastMessageContent = 'The latest message',
  int unreadCount = 0,
}) {
  final now = lastActivityAt ?? DateTime.now().millisecondsSinceEpoch;
  return ConversationSummaryEntity(
    id: id,
    otherUserId: otherUserId,
    lastActivityAt: now,
    lastMessageContent: lastMessageContent,
    lastMessageSenderId: 'current-user',
    lastMessageCreatedAt: now,
    unreadCount: unreadCount,
  );
}

ChatCubit _createChatCubit([_WidgetRepository? providedRepository]) {
  final repository = providedRepository ?? _WidgetRepository();
  return ChatCubit(
    conversationId: 'widget-test',
    otherUserId: 'other-user',
    listenMessagesUseCase: ListenMessagesUseCase(
      repositoryAbstraction: repository,
    ),
    getConversationSummaryUseCase: GetConversationSummaryUseCase(
      repository: repository,
    ),
    listenTypingUseCase: ListenTypingUseCase(repository: repository),
    listenPresenceUseCase: ListenPresenceUseCase(repository: repository),
    setTypingUseCase: SetTypingUseCase(repository: repository),
    getOlderMessagesUseCase: GetOlderMessagesUseCase(
      repositoryAbstraction: repository,
    ),
    getNewerMessagesUseCase: GetNewerMessagesUseCase(repository: repository),
    sendMessageUseCase: SendMessageUseCase(repositoryAbstraction: repository),
    updateMessageReceiptUseCase: UpdateMessageReceiptUseCase(
      repository: repository,
    ),
    pendingMessagesLocalDataSource: _WidgetPendingMessagesDataSource(),
    conversationClock: ConversationClock(
      synchronizeConversationClockUseCase: SynchronizeConversationClockUseCase(
        repository: repository,
      ),
    ),
  );
}

class _WidgetRepository implements ConversationsRepositoryAbstraction {
  final StreamController<Either<Failure, Map<String, dynamic>>>
  conversationSnapshots = StreamController.broadcast(sync: true);
  final StreamController<Either<Failure, Map<String, dynamic>>>
  typingSnapshots = StreamController.broadcast(sync: true);
  Failure? conversationsFailure;
  Object? olderPageError;
  Completer<Either<Failure, ChatPage>>? olderPageCompleter;
  Completer<Either<Failure, ChatPage>>? olderMessagePageCompleter;
  int listenConversationsCalls = 0;
  int getOlderConversationsCalls = 0;
  int getMessagesPageCalls = 0;
  int listenMessageCalls = 0;
  int sendMessageCalls = 0;
  final List<CancelToken> typingCancelTokens = [];

  void emitConversationsSnapshot(Map<String, dynamic> snapshot) {
    conversationSnapshots.add(Right(snapshot));
  }

  void emitTypingSnapshot(Map<String, dynamic> snapshot) {
    typingSnapshots.add(Right(snapshot));
  }

  Future<void> close() async {
    await conversationSnapshots.close();
    await typingSnapshots.close();
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenConversations({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    listenConversationsCalls++;
    final failure = conversationsFailure;
    if (failure != null) return Left(failure);
    return Right(conversationSnapshots.stream);
  }

  @override
  Future<Either<Failure, ChatPage>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  }) {
    getOlderConversationsCalls++;
    final error = olderPageError;
    if (error != null) return Future.error(error);
    return olderPageCompleter?.future ??
        Future.value(
          const Right(ChatPage(items: [], nextCursor: null, hasMore: false)),
        );
  }

  @override
  Future<Either<Failure, ChatPage>> getMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String orderBy,
    ChatPaginationCursor? cursor,
    int pageSize = 50,
    required CancelToken cancelToken,
  }) {
    getMessagesPageCalls++;
    return olderMessagePageCompleter?.future ??
        Future.value(
          const Right(ChatPage(items: [], nextCursor: null, hasMore: false)),
        );
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenMessages({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required CancelToken cancelToken,
  }) async {
    listenMessageCalls++;
    return Right(
      Stream<Either<Failure, Map<String, dynamic>>>.value(
        const Right(<String, dynamic>{}),
      ),
    );
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenPresence({
    required String userId,
    required CancelToken cancelToken,
  }) async => Right(Stream.empty());

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  }) async {
    typingCancelTokens.add(cancelToken);
    return Right(typingSnapshots.stream);
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required MessageEntity message,
    required CancelToken cancelToken,
  }) async {
    sendMessageCalls++;
    return Right(message.copyWith(isPending: false, isFailed: false));
  }

  @override
  Future<Either<Failure, bool>> setTyping({
    required String conversationId,
    required String userId,
    required CancelToken cancelToken,
  }) async => const Right(true);

  @override
  Future<Either<Failure, bool>> updateMessageReceipt({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required bool markDeliveredAt,
    required DateTime? deliveredAt,
    required bool markSeen,
    required CancelToken cancelToken,
  }) async => const Right(true);

  @override
  Future<Either<Failure, DateTime>> synchronizeConversationClock({
    required String userId,
    required CancelToken cancelToken,
  }) async => Right(DateTime.now().toUtc());

  @override
  Future<Either<Failure, bool>> clearConversationUnreadCount({
    required String viewerId,
    required String conversationId,
    required CancelToken cancelToken,
  }) async => const Right(true);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WidgetUserDataRepository implements GetUserDataRepositoryAbstraction {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WidgetPendingMessagesDataSource
    implements PendingMessagesLocalDataSource {
  @override
  Future<List<PendingLocalMessage>> getAfter({
    required String accountId,
    required String conversationId,
    int? createdAtInclusive,
  }) async => const [];

  @override
  Future<void> save({
    required String accountId,
    required String conversationId,
    required String recipientId,
    required MessageEntity message,
  }) async {}

  @override
  Future<void> delete({
    required String accountId,
    required String conversationId,
    required String messageId,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
