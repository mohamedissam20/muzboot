import '../../domain/entities/create_brand_account_result_entity.dart';

class CreateBrandAccountResultModel extends CreateBrandAccountResultEntity {
  const CreateBrandAccountResultModel({
    required super.accessToken,
    required super.refreshToken,
    required super.createdId,
    super.imageUrl,
  });

  factory CreateBrandAccountResultModel.fromJson(Map<String, dynamic> json) {
    return CreateBrandAccountResultModel(
      accessToken: requiredString(json, 'accessToken'),
      refreshToken: requiredString(json, 'refreshToken'),
      createdId: requiredString(json, 'createdId'),
    );
  }

  static String requiredString(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Account response is missing $key');
    }
    return value.trim();
  }
}
