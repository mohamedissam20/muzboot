import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class SupabaseSessionModel {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final DateTime expiresAt;
  final List<String> providers;

  const SupabaseSessionModel({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.expiresAt,
    required this.providers,
  });

  factory SupabaseSessionModel.fromJson(Map<String, dynamic> json) {
    final String accessToken = json['access_token'] as String? ?? '';
    final String refreshToken = json['refresh_token'] as String? ?? '';
    final dynamic userData = json['user'];
    final Map<String, dynamic>? user = userData is Map<String, dynamic>
        ? userData
        : null;
    final dynamic appMetadataValue = user?['app_metadata'];
    final Map<String, dynamic>? appMetadata =
        appMetadataValue is Map<String, dynamic> ? appMetadataValue : null;
    final dynamic providersValue = appMetadata?['providers'];
    final List<String> providers = [];
    if (providersValue != null) {
      if (providersValue is! List<dynamic>) {
        throw const FormatException('Supabase provider metadata was invalid');
      }
      for (final dynamic providerValue in providersValue) {
        if (providerValue is! String || providerValue.isEmpty) {
          throw const FormatException(
            'Supabase provider metadata was incomplete',
          );
        }
        providers.add(providerValue);
      }
    }
    final String userId = user?['id'] as String? ?? '';
    final dynamic expiresInValue = json['expires_in'];
    final int? expiresIn = expiresInValue is int
        ? expiresInValue
        : expiresInValue is num
        ? expiresInValue.toInt()
        : null;
    final dynamic expiresAtValue = json['expires_at'];
    final int? expiresAtEpoch = expiresAtValue is int
        ? expiresAtValue
        : expiresAtValue is num
        ? expiresAtValue.toInt()
        : null;

    if (accessToken.isEmpty ||
        refreshToken.isEmpty ||
        userId.isEmpty ||
        (expiresIn == null && expiresAtEpoch == null)) {
      throw FormatException('Supabase returned an incomplete session');
    }

    final DateTime expiresAt = expiresAtEpoch == null
        ? DateTime.now().add(Duration(seconds: expiresIn!))
        : DateTime.fromMillisecondsSinceEpoch(expiresAtEpoch * 1000);

    return SupabaseSessionModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      userId: userId,
      expiresAt: expiresAt,
      providers: providers,
    );
  }

  SupabaseSessionEntity toEntity() => SupabaseSessionEntity(
    accessToken: accessToken,
    refreshToken: refreshToken,
    userId: userId,
    expiresAt: expiresAt,
    providers: providers,
  );
}
