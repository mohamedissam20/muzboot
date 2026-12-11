import 'package:equatable/equatable.dart';

import 'package:shopping/user/core/features/item/domain/entities/review/reviews_entity.dart';

class SelectProductStates extends Equatable {
  final bool startLoading;
  final int selectedImage;
  final Map<String, int> selectedSpecifies;
  final List<String> selectedAdditions;
  final num productPrice;
  final int counter;
  final bool isReviewsLoading;
  final bool isReviewsOpened;
  final List<ReviewsEntity>? reviews;

  const SelectProductStates({
    required this.startLoading,
    required this.selectedImage,
    required this.selectedSpecifies,
    required this.selectedAdditions,
    required this.productPrice,
    required this.counter,
    required this.isReviewsLoading,
    required this.isReviewsOpened,
    required this.reviews,
  });

  factory SelectProductStates.initial() {
    return SelectProductStates(
      startLoading: false,
      selectedImage: 0,
      selectedSpecifies: {},
      selectedAdditions: [],
      productPrice: 0,
      counter: 1,
      isReviewsLoading: false,
      isReviewsOpened: false,
      reviews: [],
    );
  }

  SelectProductStates copyWith({
    bool? startLoading,
    int? selectedImage,
    Map<String, int>? selectedSpecifies,
    List<String>? selectedAdditions,
    num? productPrice,
    int? counter,
    bool? isReviewsLoading,
    bool? isReviewsOpened,
    List<ReviewsEntity>? reviews,
  }) {
    return SelectProductStates(
      startLoading: startLoading ?? this.startLoading,
      selectedImage: selectedImage ?? this.selectedImage,
      selectedSpecifies: selectedSpecifies ?? this.selectedSpecifies,
      selectedAdditions: selectedAdditions ?? this.selectedAdditions,
      productPrice: productPrice ?? this.productPrice,
      counter: counter ?? this.counter,
      isReviewsLoading: isReviewsLoading ?? this.isReviewsLoading,
      isReviewsOpened: isReviewsOpened ?? this.isReviewsOpened,
      reviews: reviews ?? this.reviews,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    selectedImage,
    selectedSpecifies,
    selectedAdditions,
    productPrice,
    counter,
    isReviewsLoading,
    isReviewsOpened,
    reviews,
  ];
}

class FinishSubmittingProduct extends SelectProductStates {
  final bool anyCartChanges;
  final SelectProductStates previousState;
  FinishSubmittingProduct({
    required this.previousState,
    required this.anyCartChanges,
  }) : super(
         startLoading: previousState.startLoading,
         selectedImage: previousState.selectedImage,
         selectedSpecifies: previousState.selectedSpecifies,
         selectedAdditions: previousState.selectedAdditions,
         productPrice: previousState.productPrice,
         counter: previousState.counter,
         isReviewsLoading: previousState.isReviewsLoading,
         isReviewsOpened: previousState.isReviewsOpened,
         reviews: previousState.reviews,
       );
}
