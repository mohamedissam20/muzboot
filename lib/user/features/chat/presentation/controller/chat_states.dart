import 'package:equatable/equatable.dart';

class ChatStates extends Equatable {
  final int newState;

  const ChatStates({
    required this.newState,
  });

  factory ChatStates.initial(){
    return const ChatStates(
      newState: 0,
    );
  }

  ChatStates copyWith({
    int? newState,
  }) {
    return ChatStates(
      newState: newState ?? this.newState,
    );
  }

  @override
  List<Object?> get props => [
    newState,
  ];
}
