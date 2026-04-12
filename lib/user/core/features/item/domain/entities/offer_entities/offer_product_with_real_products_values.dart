import 'package:equatable/equatable.dart';

import '../product_entities/product_entity.dart';

class OfferProductWithRealProductsValues extends Equatable{
  final ProductEntity offerProduct;
  final num offerProductOfferPieces;

  const OfferProductWithRealProductsValues({
    required this.offerProduct,
    required this.offerProductOfferPieces,
  });

  OfferProductWithRealProductsValues copyWith({
    ProductEntity? offerProduct,
    num? offerProductOfferPieces,
  }){
    return OfferProductWithRealProductsValues(
      offerProduct: offerProduct ?? this.offerProduct,
      offerProductOfferPieces: offerProductOfferPieces ?? this.offerProductOfferPieces,
    );
  }

  @override
  List<Object?> get props => [
    offerProduct,
    offerProductOfferPieces,
  ];
}