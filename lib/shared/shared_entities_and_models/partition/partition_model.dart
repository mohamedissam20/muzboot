

import 'partition_entity.dart';

class PartitionModel extends PartitionEntity {

  static const String partitionNameEndPoint = "partition_name";
  static const String partitionImageEndPoint = "partition_image";

  const PartitionModel({
    required super.partitionName,
    required super.partitionImage,
  });

  factory PartitionModel.fromJson(Map<String, dynamic> json) {

    return PartitionModel(
      partitionName: json[partitionNameEndPoint],
      partitionImage:  json[partitionImageEndPoint],
    );
  }

  Map<String, dynamic> toMap(){
    return {
      partitionNameEndPoint : partitionName,
      partitionImageEndPoint : partitionImage,
    };
  }
}