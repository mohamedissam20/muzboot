import 'package:equatable/equatable.dart';

class PartitionEntity extends Equatable{
  final String partitionName;
  final String partitionImage;

  const PartitionEntity({
    required this.partitionName,
    required this.partitionImage,
  });

  @override
  List<Object?> get props => [
    partitionName,
    partitionImage,
  ];
}