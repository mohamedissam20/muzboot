import 'package:shopping/user/core/utils/json_value_reader.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/remote_preferences_entity.dart';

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
    final bool? isAnonymous = JsonValueReader.optionalBool(json, isAnonymousEndPoint);

    final Map<String, dynamic> userMetadata = JsonValueReader.optionalMap(json, userMetadataEndPoint);
    final Map<String, dynamic> remotePreferences = JsonValueReader.optionalMap(userMetadata, 'remote_preferences');
    JsonValueReader.optionalBool(remotePreferences, 'basic_info_skipped');
    JsonValueReader.optionalBool(remotePreferences, 'at_least_one_location_skipped');
    final String? registrationAttemptId = JsonValueReader.optionalString(userMetadata, 'registration_attempt_id');

    return AuthenticationUserModel(
      id: JsonValueReader.requiredString(json, idEndPoint),
      aud: JsonValueReader.optionalString(json, audEndPoint),
      role: JsonValueReader.optionalString(json, roleEndPoint),
      email: JsonValueReader.optionalString(json, emailEndPoint),
      emailConfirmedAt: JsonValueReader.optionalString(json, emailConfirmedAtEndPoint),
      phone: JsonValueReader.optionalString(json, phoneEndPoint),
      phoneConfirmedAt: JsonValueReader.optionalString(json, phoneConfirmedAtEndPoint),
      confirmedAt: JsonValueReader.optionalString(json, confirmedAtEndPoint),
      confirmationSentAt: JsonValueReader.optionalString(json, confirmationSentAtEndPoint),
      createdAt: JsonValueReader.optionalString(json, createdAtEndPoint),
      updatedAt: JsonValueReader.optionalString(json, updatedAtEndPoint),
      lastSignInAt: JsonValueReader.optionalString(json, lastSignInAtEndPoint),
      appMetadata: JsonValueReader.optionalMap(json, appMetadataEndPoint),
      userMetadata: userMetadata,
      registrationAttemptId: registrationAttemptId,
      identities: JsonValueReader.optionalMapList(json, identitiesEndPoint),
      isAnonymous: isAnonymous ?? false,
    );
  }

  AuthenticationUserEntity toEntity() {
    final Map<String, dynamic> remotePreferencesJson = JsonValueReader.optionalMap(userMetadata, 'remote_preferences');
    final bool? basicInfoSkipped = JsonValueReader.optionalBool(remotePreferencesJson, 'basic_info_skipped');
    final bool? atLeastOneLocationSkipped = JsonValueReader.optionalBool(remotePreferencesJson, 'at_least_one_location_skipped');

    return AuthenticationUserEntity(
      id: id,
      email: email,
      emailConfirmedAt: emailConfirmedAt,
      phone: phone,
      phoneConfirmedAt: phoneConfirmedAt,
      isAnonymous: isAnonymous,
      remotePreferences: RemotePreferencesEntity(basicInfoSkipped: basicInfoSkipped ?? false, atLeastOneLocationSkipped: atLeastOneLocationSkipped ?? false),
      registrationAttemptId: registrationAttemptId,
    );
  }
}
