import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/chat/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/chat/presentation/controller/chat_states.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChatCubit chatCubit = context.read<ChatCubit>();
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                chatCubit.switchMethod();
              },
              child: Text('Switch Method'),
            ),
          ),
          SizedBox(height: 30),
          BlocSelector<ChatCubit, ChatStates, bool>(
            selector: (ChatStates state) => state.trz,
            builder: (BuildContext context, bool trz) {
              return Container(
                color: trz ? Colors.green : Colors.red,
                height: 100,
                width: 100,
                child: Center(
                  child: Text(trz ? 'TRZ is ON' : 'TRZ is OFF', style: const TextStyle(color: Colors.white)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
