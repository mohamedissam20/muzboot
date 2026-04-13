import '../../../../../shared/shared_entities_and_models/brand/brand_entity.dart';

class ItemsScreenParametersEntity{
  final String partitionId;
  final BrandEntity brandEntity;

  const ItemsScreenParametersEntity({
    required this.partitionId,
    required this.brandEntity,
  });
}