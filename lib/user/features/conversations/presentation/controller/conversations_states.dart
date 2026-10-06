import 'package:equatable/equatable.dart';

class ConversationsStates extends Equatable {
  final bool trz;

  const ConversationsStates({
    required this.trz,
  });

  factory ConversationsStates.initial(){
    return const ConversationsStates(
      trz: true,
    );
  }

  ConversationsStates copyWith({
    bool? trz,
  }) {
    return ConversationsStates(
      trz: trz ?? this.trz,
    );
  }

  @override
  List<Object?> get props => [
    trz,
  ];
}
