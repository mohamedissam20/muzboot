import '../../domain/entities/partition_entity.dart';

class PartitionModel extends PartitionEntity {
  static const String partitionIdEndPoint = "partition_id";
  static const String partitionNameEndPoint = "partition_name";
  static const String partitionImageEndPoint = "partition_image";

  const PartitionModel({
    required super.partitionId,
    required super.partitionName,
    required super.partitionImage,
  });

  factory PartitionModel.fromJson(Map<String, dynamic> json) {
    return PartitionModel(
      partitionId: json[partitionIdEndPoint],
      partitionName: json[partitionNameEndPoint],
      partitionImage: json[partitionImageEndPoint],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      partitionIdEndPoint: partitionId,
      partitionNameEndPoint: partitionName,
      partitionImageEndPoint: partitionImage,
    };
  }

  factory PartitionModel.fromEntity(PartitionEntity entity) {
    return PartitionModel(
      partitionId: entity.partitionId,
      partitionName: entity.partitionName,
      partitionImage: entity.partitionImage,
    );
  }

  PartitionEntity toEntity() {
    return PartitionEntity(
      partitionId: partitionId,
      partitionName: partitionName,
      partitionImage: partitionImage,
    );
  }
}
