import 'package:equatable/equatable.dart';
import 'package:shopping/shared/app_constants.dart';

class CartStates extends Equatable{
  final LoadingState startLoading;
  final Map<String,bool> isDeletingItemsMap;

  const CartStates({
    required this.startLoading,
    required this.isDeletingItemsMap,
  });

  factory CartStates.initial() {
    return CartStates(
      startLoading : Loading(),
      isDeletingItemsMap : {},
    );
  }

  CartStates copyWith({
    LoadingState? startLoading,
    Map<String,bool>? isDeletingItemsMap,
  }) {
    return CartStates(
      startLoading : startLoading ?? this.startLoading,
      isDeletingItemsMap : isDeletingItemsMap ?? this.isDeletingItemsMap,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    isDeletingItemsMap,
  ];
}