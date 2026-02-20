import 'package:equatable/equatable.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_product_with_real_products_values.dart';

class SubmitOfferStates extends Equatable {

  final LoadingState startLoading;
  final bool offerExpirationDateColorIndex;
  final bool hasNoExpirationDate;
  final bool enableMaxPieces;
  final String expirationDate;
  final double range;
  final int counter;
  final List<OfferProductWithRealProductsValues> offerProducts;

  const SubmitOfferStates({
    required this.startLoading,
    required this.offerExpirationDateColorIndex,
    required this.hasNoExpirationDate,
    required this.enableMaxPieces,
    required this.expirationDate,
    required this.range,
    required this.counter,
    required this.offerProducts,
  });

  factory SubmitOfferStates.initial() {
    return SubmitOfferStates(
      startLoading : Loading(),
      offerExpirationDateColorIndex : true,
      hasNoExpirationDate : false,
      enableMaxPieces : false,
      expirationDate : "",
      range : 0,
      counter : 1,
      offerProducts : [],
    );
  }

  SubmitOfferStates copyWith({
    LoadingState? startLoading,
    bool? offerNameSuccessColor,
    bool? newPriceSuccessColor,
    bool? offerExpirationDateColorIndex,
    bool? hasNoExpirationDate,
    bool? enableMaxPieces,
    String? expirationDate,
    double? range,
    int? counter,
    List<OfferProductWithRealProductsValues>? offerProducts,
    String? defaultOfferName,
  }) {
    return SubmitOfferStates(
      startLoading : startLoading ?? this.startLoading,
      offerExpirationDateColorIndex : offerExpirationDateColorIndex ?? this.offerExpirationDateColorIndex,
      hasNoExpirationDate : hasNoExpirationDate ?? this.hasNoExpirationDate,
      enableMaxPieces : enableMaxPieces ?? this.enableMaxPieces,
      expirationDate : expirationDate ?? this.expirationDate,
      range : range ?? this.range,
      counter : counter ?? this.counter,
      offerProducts : offerProducts ?? this.offerProducts,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    offerExpirationDateColorIndex,
    hasNoExpirationDate,
    enableMaxPieces,
    expirationDate,
    range,
    counter,
    offerProducts,
  ];
}

class FinishSelectingDate extends SubmitOfferStates {
  final DateTime pickedDate;

  FinishSelectingDate({
    required SubmitOfferStates previousState,
    required this.pickedDate,
  }) : super(
    startLoading : previousState.startLoading,
    offerExpirationDateColorIndex : previousState.offerExpirationDateColorIndex,
    hasNoExpirationDate : previousState.hasNoExpirationDate,
    enableMaxPieces : previousState.enableMaxPieces,
    expirationDate : previousState.expirationDate,
    range : previousState.range,
    counter : previousState.counter,
    offerProducts : previousState.offerProducts,
  );
}

class FinishSubmitting extends SubmitOfferStates {

  FinishSubmitting({
    required SubmitOfferStates previousState,
  }) : super(
    startLoading : previousState.startLoading,
    offerExpirationDateColorIndex : previousState.offerExpirationDateColorIndex,
    hasNoExpirationDate : previousState.hasNoExpirationDate,
    enableMaxPieces : previousState.enableMaxPieces,
    expirationDate : previousState.expirationDate,
    range : previousState.range,
    counter : previousState.counter,
    offerProducts : previousState.offerProducts,
  );
}