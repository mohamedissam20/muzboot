import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../domain/entities/banners_with_real_offer_values.dart';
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
  final List<BannersWithRealOfferValues> banners;
  final List<PartitionEntity> partitions;
  final List<RealValuesAbstractClass> topRated;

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
