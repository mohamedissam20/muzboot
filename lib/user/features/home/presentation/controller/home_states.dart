import 'package:equatable/equatable.dart';

import '../../domain/entities/partition_entity.dart';

sealed class HomeStates extends Equatable {
  const HomeStates();

  @override
  List<Object?> get props => <Object?>[];
}

class HomeLoading extends HomeStates {
  const HomeLoading();
}

class HomeLoaded extends HomeStates {
  final List banners;
  final List<PartitionEntity> partitions;
  final List topRated;

  const HomeLoaded({
    required this.banners,
    required this.partitions,
    required this.topRated,
  });

  @override
  List<Object?> get props => <Object?>[banners, partitions, topRated];
}

class HomeError extends HomeStates {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => <Object?>[message];
}
