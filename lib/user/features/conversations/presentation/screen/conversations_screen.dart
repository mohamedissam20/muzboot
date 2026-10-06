import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_states.dart';

class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ConversationsCubit chatCubit = context.read<ConversationsCubit>();
    return Scaffold(
      body: SizedBox(
        height: 200,
        width: 200,
        child: Center(
          child: Text('Conversations'),
        ),
      ),
    );
  }
}
