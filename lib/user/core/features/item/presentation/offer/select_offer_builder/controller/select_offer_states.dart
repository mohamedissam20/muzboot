import 'package:equatable/equatable.dart';

import '../../../../domain/entities/review/reviews_entity.dart';

enum CurrentTap { specifies, additions }

class SelectOfferStates extends Equatable {
  static const _unset = Object();

  final bool startLoading;
  final int selectedImage;
  final int? openedSpecificsAndAdditions;
  final List<String> checkedProducts;
  final CurrentTap currentTap;
  final Map<String, int> offerProductPiecesCounter;
  final Map<String, Map<String, Map<String, String>>> selectedSpecifies;
  final Map<String, Map<String, Map<String, double>>> selectedAdditions;
  final double oldPrice;
  final double newPrice;
  final int counter;
  final bool isReviewsLoading;
  final bool isReviewsOpened;
  final List<ReviewsEntity>? reviews;

  const SelectOfferStates({
    required this.startLoading,
    required this.selectedImage,
    required this.openedSpecificsAndAdditions,
    required this.checkedProducts,
    required this.currentTap,
    required this.offerProductPiecesCounter,
    required this.selectedSpecifies,
    required this.selectedAdditions,
    required this.oldPrice,
    required this.newPrice,
    required this.counter,
    required this.isReviewsLoading,
    required this.isReviewsOpened,
    required this.reviews,
  });

  factory SelectOfferStates.initial() {
    return SelectOfferStates(
      startLoading: false,
      selectedImage: 0,
      openedSpecificsAndAdditions: null,
      checkedProducts: [],
      currentTap: CurrentTap.specifies,
      offerProductPiecesCounter: {},
      selectedSpecifies: {},
      selectedAdditions: {},
      oldPrice: 0,
      newPrice: 0,
      counter: 1,
      isReviewsLoading: false,
      isReviewsOpened: false,
      reviews: null,
    );
  }

  SelectOfferStates copyWith({
    bool? startLoading,
    int? selectedImage,
    Object? openedSpecificsAndAdditions = _unset,
    List<String>? checkedProducts,
    CurrentTap? currentTap,
    Map<String, int>? offerProductPiecesCounter,
    Map<String, Map<String, Map<String, String>>>? selectedSpecifies,
    Map<String, Map<String, Map<String, double>>>? selectedAdditions,
    double? oldPrice,
    double? newPrice,
    int? counter,
    bool? isReviewsLoading,
    bool? isReviewsOpened,
    List<ReviewsEntity>? reviews,
  }) {
    return SelectOfferStates(
      startLoading: startLoading ?? this.startLoading,
      selectedImage: selectedImage ?? this.selectedImage,
      openedSpecificsAndAdditions: openedSpecificsAndAdditions == _unset
          ? this.openedSpecificsAndAdditions
          : openedSpecificsAndAdditions as int?,
      checkedProducts: checkedProducts ?? this.checkedProducts,
      currentTap: currentTap ?? this.currentTap,
      offerProductPiecesCounter:
          offerProductPiecesCounter ?? this.offerProductPiecesCounter,
      selectedSpecifies: selectedSpecifies ?? this.selectedSpecifies,
      selectedAdditions: selectedAdditions ?? this.selectedAdditions,
      oldPrice: oldPrice ?? this.oldPrice,
      newPrice: newPrice ?? this.newPrice,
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
    openedSpecificsAndAdditions,
    checkedProducts,
    currentTap,
    offerProductPiecesCounter,
    selectedSpecifies,
    selectedAdditions,
    oldPrice,
    newPrice,
    counter,
    isReviewsLoading,
    isReviewsOpened,
    reviews,
  ];
}

class FinishSubmittingOffer extends SelectOfferStates {
  final bool anyCartChanges;
  final SelectOfferStates previousState;
  FinishSubmittingOffer({
    required this.previousState,
    required this.anyCartChanges,
  }) : super(
         startLoading: previousState.startLoading,
         selectedImage: previousState.selectedImage,
         openedSpecificsAndAdditions: previousState.openedSpecificsAndAdditions,
         checkedProducts: previousState.checkedProducts,
         currentTap: previousState.currentTap,
         offerProductPiecesCounter: previousState.offerProductPiecesCounter,
         selectedSpecifies: previousState.selectedSpecifies,
         selectedAdditions: previousState.selectedAdditions,
         oldPrice: previousState.oldPrice,
         newPrice: previousState.newPrice,
         counter: previousState.counter,
         isReviewsLoading: previousState.isReviewsLoading,
         isReviewsOpened: previousState.isReviewsOpened,
         reviews: previousState.reviews,
       );
}
