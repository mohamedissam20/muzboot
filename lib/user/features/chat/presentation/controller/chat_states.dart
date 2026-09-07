import 'package:equatable/equatable.dart';

class ChatStates extends Equatable {
  final bool trz;

  const ChatStates({
    required this.trz,
  });

  factory ChatStates.initial(){
    return const ChatStates(
      trz: true,
    );
  }

  ChatStates copyWith({
    bool? trz,
  }) {
    return ChatStates(
      trz: trz ?? this.trz,
    );
  }

  @override
  List<Object?> get props => [
    trz,
  ];
}
