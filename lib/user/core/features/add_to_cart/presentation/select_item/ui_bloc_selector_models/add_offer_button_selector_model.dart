import 'package:equatable/equatable.dart';

class AddOfferButtonModel extends Equatable{
  final int checkedProductsLength;
  final bool startLoading;

  const AddOfferButtonModel({required this.checkedProductsLength,required this.startLoading});

  @override
  List<Object?> get props => [
    checkedProductsLength,
    startLoading,
  ];
}