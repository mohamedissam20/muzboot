import 'package:equatable/equatable.dart';
import '../brand/brand_entity.dart';

class ItemsScreenParametersEntity extends Equatable{
  final String partitionId;
  final BrandEntity brandEntity;

  const ItemsScreenParametersEntity({
    required this.partitionId,
    required this.brandEntity,
  });

  @override
  List<Object?> get props => [
    partitionId,
    brandEntity,
  ];
}