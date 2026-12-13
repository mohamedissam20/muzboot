import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/remote_preferences_entity.dart';

class AuthenticationUserModel extends AuthenticationUserEntity {
  static const String idEndPoint = 'id';
  static const String audEndPoint = 'aud';
  static const String roleEndPoint = 'role';
  static const String emailEndPoint = 'email';
  static const String emailConfirmedAtEndPoint = 'email_confirmed_at';
  static const String phoneEndPoint = 'phone';
  static const String phoneConfirmedAtEndPoint = 'phone_confirmed_at';
  static const String confirmedAtEndPoint = 'confirmed_at';
  static const String confirmationSentAtEndPoint = 'confirmation_sent_at';
  static const String createdAtEndPoint = 'created_at';
  static const String updatedAtEndPoint = 'updated_at';
  static const String lastSignInAtEndPoint = 'last_sign_in_at';
  static const String appMetadataEndPoint = 'app_metadata';
  static const String userMetadataEndPoint = 'user_metadata';
  static const String identitiesEndPoint = 'identities';
  static const String isAnonymousEndPoint = 'is_anonymous';

  final String? aud;
  final String? role;
  final String? confirmedAt;
  final String? confirmationSentAt;
  final String? createdAt;
  final String? updatedAt;
  final String? lastSignInAt;
  final Map<String, dynamic> appMetadata;
  final Map<String, dynamic> userMetadata;
  final List<Map<String, dynamic>> identities;

  const AuthenticationUserModel({
    required super.id,
    super.email,
    super.emailConfirmedAt,
    super.phone,
    super.phoneConfirmedAt,
    super.isAnonymous = false,
    this.aud,
    this.role,
    this.confirmedAt,
    this.confirmationSentAt,
    this.createdAt,
    this.updatedAt,
    this.lastSignInAt,
    this.appMetadata = const <String, dynamic>{},
    this.userMetadata = const <String, dynamic>{},
    this.identities = const <Map<String, dynamic>>[],
    super.registrationAttemptId,
  });

  factory AuthenticationUserModel.fromJson(Map<String, dynamic> json) {
    final Object? isAnonymous = json[isAnonymousEndPoint];
    if (isAnonymous != null && isAnonymous is! bool) {
      throw const FormatException(
        'Authentication response has an invalid anonymous-user value',
      );
    }

    final Map<String, dynamic> userMetadata = optionalMap(
      json,
      userMetadataEndPoint,
    );
    final Map<String, dynamic> remotePreferences = optionalMap(
      userMetadata,
      'remote_preferences',
    );
    final Object? basicInfoSkipped = remotePreferences['basic_info_skipped'];
    final Object? atLeastOneLocationSkipped =
        remotePreferences['at_least_one_location_skipped'];
    final Object? registrationAttemptId =
        userMetadata['registration_attempt_id'];
    if (basicInfoSkipped != null && basicInfoSkipped is! bool) {
      throw const FormatException(
        'Authentication response has an invalid basic_info_skipped value',
      );
    }
    if (atLeastOneLocationSkipped != null &&
        atLeastOneLocationSkipped is! bool) {
      throw const FormatException(
        'Authentication response has an invalid at_least_one_location_skipped value',
      );
    }
    if (registrationAttemptId != null && registrationAttemptId is! String) {
      throw const FormatException(
        'Authentication response has an invalid registration_attempt_id value',
      );
    }

    return AuthenticationUserModel(
      id: requiredString(json, idEndPoint),
      aud: optionalString(json, audEndPoint),
      role: optionalString(json, roleEndPoint),
      email: optionalString(json, emailEndPoint),
      emailConfirmedAt: optionalString(json, emailConfirmedAtEndPoint),
      phone: optionalString(json, phoneEndPoint),
      phoneConfirmedAt: optionalString(json, phoneConfirmedAtEndPoint),
      confirmedAt: optionalString(json, confirmedAtEndPoint),
      confirmationSentAt: optionalString(json, confirmationSentAtEndPoint),
      createdAt: optionalString(json, createdAtEndPoint),
      updatedAt: optionalString(json, updatedAtEndPoint),
      lastSignInAt: optionalString(json, lastSignInAtEndPoint),
      appMetadata: optionalMap(json, appMetadataEndPoint),
      userMetadata: userMetadata,
      registrationAttemptId: registrationAttemptId as String?,
      identities: optionalMapList(json, identitiesEndPoint),
      isAnonymous: isAnonymous as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      idEndPoint: id,
      audEndPoint: aud,
      roleEndPoint: role,
      emailEndPoint: email,
      emailConfirmedAtEndPoint: emailConfirmedAt,
      phoneEndPoint: phone,
      phoneConfirmedAtEndPoint: phoneConfirmedAt,
      confirmedAtEndPoint: confirmedAt,
      confirmationSentAtEndPoint: confirmationSentAt,
      createdAtEndPoint: createdAt,
      updatedAtEndPoint: updatedAt,
      lastSignInAtEndPoint: lastSignInAt,
      appMetadataEndPoint: appMetadata,
      userMetadataEndPoint: userMetadata,
      identitiesEndPoint: identities,
      isAnonymousEndPoint: isAnonymous,
    };
  }

  AuthenticationUserEntity toEntity() {
    final Map<String, dynamic> remotePreferencesJson = optionalMap(
      userMetadata,
      'remote_preferences',
    );
    final Object? basicInfoSkipped =
        remotePreferencesJson['basic_info_skipped'];
    final Object? atLeastOneLocationSkipped =
        remotePreferencesJson['at_least_one_location_skipped'];

    if (basicInfoSkipped != null && basicInfoSkipped is! bool) {
      throw const FormatException(
        'Authentication response has an invalid basic_info_skipped value',
      );
    }
    if (atLeastOneLocationSkipped != null &&
        atLeastOneLocationSkipped is! bool) {
      throw const FormatException(
        'Authentication response has an invalid at_least_one_location_skipped value',
      );
    }

    return AuthenticationUserEntity(
      id: id,
      email: email,
      emailConfirmedAt: emailConfirmedAt,
      phone: phone,
      phoneConfirmedAt: phoneConfirmedAt,
      isAnonymous: isAnonymous,
      remotePreferences: RemotePreferencesEntity(
        basicInfoSkipped: basicInfoSkipped as bool? ?? false,
        atLeastOneLocationSkipped: atLeastOneLocationSkipped as bool? ?? false,
      ),
      registrationAttemptId: registrationAttemptId,
    );
  }

  static String requiredString(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Authentication response is missing $key');
    }
    return value.trim();
  }

  static String? optionalString(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw FormatException(
        'Authentication response has an invalid $key value',
      );
    }
    return value;
  }

  static Map<String, dynamic> optionalMap(
    Map<String, dynamic> json,
    String key,
  ) {
    final Object? value = json[key];
    if (value == null) {
      return <String, dynamic>{};
    }
    if (value is! Map) {
      throw FormatException(
        'Authentication response has an invalid $key value',
      );
    }
    return Map<String, dynamic>.from(value);
  }

  static List<Map<String, dynamic>> optionalMapList(
    Map<String, dynamic> json,
    String key,
  ) {
    final Object? value = json[key];
    if (value == null) {
      return <Map<String, dynamic>>[];
    }
    if (value is! List) {
      throw FormatException(
        'Authentication response has an invalid $key value',
      );
    }

    final List<Map<String, dynamic>> values = <Map<String, dynamic>>[];
    for (final Object? item in value) {
      if (item is! Map) {
        throw FormatException(
          'Authentication response has an invalid item in $key',
        );
      }
      values.add(Map<String, dynamic>.from(item));
    }
    return values;
  }
}
