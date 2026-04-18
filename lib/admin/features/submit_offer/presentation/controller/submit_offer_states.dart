import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';

class SubmitOfferStates extends Equatable {
  static const _unset = Object();

  final LoadingState startLoading;
  final bool offerExpirationDateSuccessColor;
  final bool hasNoExpirationDate;
  final bool enableMaxPieces;
  final DateTime? expirationDate;
  final double range;
  final int counter;
  final List<OfferProductWithRealProductsValues> offerProducts;
  final bool submitting;

  const SubmitOfferStates({
    required this.startLoading,
    required this.offerExpirationDateSuccessColor,
    required this.hasNoExpirationDate,
    required this.enableMaxPieces,
    required this.expirationDate,
    required this.range,
    required this.counter,
    required this.offerProducts,
    required this.submitting,
  });

  factory SubmitOfferStates.initial() {
    return SubmitOfferStates(
      startLoading: Loading(),
      offerExpirationDateSuccessColor: true,
      hasNoExpirationDate: false,
      enableMaxPieces: false,
      expirationDate: null,
      range: 0,
      counter: 1,
      offerProducts: [],
      submitting: false,
    );
  }

  SubmitOfferStates copyWith({
    LoadingState? startLoading,
    bool? offerExpirationDateSuccessColor,
    bool? hasNoExpirationDate,
    bool? enableMaxPieces,
    Object? expirationDate = _unset,
    double? range,
    int? counter,
    List<OfferProductWithRealProductsValues>? offerProducts,
    bool? submitting,
  }) {
    return SubmitOfferStates(
      startLoading: startLoading ?? this.startLoading,
      offerExpirationDateSuccessColor:
          offerExpirationDateSuccessColor ??
          this.offerExpirationDateSuccessColor,
      hasNoExpirationDate: hasNoExpirationDate ?? this.hasNoExpirationDate,
      enableMaxPieces: enableMaxPieces ?? this.enableMaxPieces,
      expirationDate: expirationDate == _unset
          ? this.expirationDate
          : expirationDate as DateTime?,
      range: range ?? this.range,
      counter: counter ?? this.counter,
      offerProducts: offerProducts ?? this.offerProducts,
      submitting: submitting ?? this.submitting,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    offerExpirationDateSuccessColor,
    hasNoExpirationDate,
    enableMaxPieces,
    expirationDate,
    range,
    counter,
    offerProducts,
    submitting,
  ];
}

class FinishSelectingDate extends SubmitOfferStates {
  final DateTime pickedDate;

  FinishSelectingDate({
    required SubmitOfferStates previousState,
    required this.pickedDate,
  }) : super(
         startLoading: previousState.startLoading,
         offerExpirationDateSuccessColor:
             previousState.offerExpirationDateSuccessColor,
         hasNoExpirationDate: previousState.hasNoExpirationDate,
         enableMaxPieces: previousState.enableMaxPieces,
         expirationDate: previousState.expirationDate,
         range: previousState.range,
         counter: previousState.counter,
         offerProducts: previousState.offerProducts,
         submitting: previousState.submitting,
       );
}

class FinishSubmitting extends SubmitOfferStates {
  FinishSubmitting({required SubmitOfferStates previousState})
    : super(
        startLoading: previousState.startLoading,
        offerExpirationDateSuccessColor:
            previousState.offerExpirationDateSuccessColor,
        hasNoExpirationDate: previousState.hasNoExpirationDate,
        enableMaxPieces: previousState.enableMaxPieces,
        expirationDate: previousState.expirationDate,
        range: previousState.range,
        counter: previousState.counter,
        offerProducts: previousState.offerProducts,
        submitting: previousState.submitting,
      );
}
