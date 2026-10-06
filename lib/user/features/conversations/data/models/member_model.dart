import 'package:shopping/user/features/conversations/domain/entities/member_entity.dart';

class MemberModel extends MemberEntity {
  static const String idEndPoint = 'id';
  static const String roleEndPoint = 'role';
  static const String joinedAtEndPoint = 'joined_at';

  const MemberModel({
    required super.id,
    required super.role,
    required super.joinedAt,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    return MemberModel(
      id: json[idEndPoint]?.toString() ?? '',
      role: json[roleEndPoint]?.toString() ?? '',
      joinedAt: _parseDateTime(json[joinedAtEndPoint]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      idEndPoint: id,
      roleEndPoint: role,
      joinedAtEndPoint: joinedAt.toIso8601String(),
    };
  }

  factory MemberModel.fromEntity(MemberEntity entity) {
    return MemberModel(
      id: entity.id,
      role: entity.role,
      joinedAt: entity.joinedAt,
    );
  }

  MemberEntity toEntity() {
    return MemberEntity(
      id: id,
      role: role,
      joinedAt: joinedAt,
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
