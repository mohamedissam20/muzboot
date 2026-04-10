import 'package:equatable/equatable.dart';

class OfferProductsModel extends Equatable{
  final int? opedSpecificsAndAdditions;
  final bool startLoading;
  final bool isCheckedProductsContainsProductName;

  const OfferProductsModel({required this.opedSpecificsAndAdditions,required this.startLoading,required this.isCheckedProductsContainsProductName});

  @override
  List<Object?> get props => [
    opedSpecificsAndAdditions,
    startLoading,
    isCheckedProductsContainsProductName,
  ];

}