import 'package:equatable/equatable.dart';

class SupabaseSessionEntity extends Equatable {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final DateTime expiresAt;
  final List<String> providers;

  const SupabaseSessionEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.expiresAt,
    this.providers = const [],
  });

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now);

  bool get hasEmailPasswordIdentity => providers.contains('email');

  @override
  List<Object?> get props => [
    accessToken,
    refreshToken,
    userId,
    expiresAt,
    providers,
  ];
}
