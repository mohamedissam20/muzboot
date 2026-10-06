import 'package:equatable/equatable.dart';

class MemberEntity extends Equatable {
  final String id;
  final String role;
  final DateTime joinedAt;

  const MemberEntity({
    required this.id,
    required this.role,
    required this.joinedAt,
  });

  @override
  List<Object?> get props => [id, role, joinedAt];
}