import '../../../brands/domain/entities/brand_entity.dart';

class ItemsScreenParametersEntity {
  final String partitionId;
  final BrandEntity brandEntity;

  const ItemsScreenParametersEntity({
    required this.partitionId,
    required this.brandEntity,
  });
}
