import 'package:equatable/equatable.dart';

class SelectedOfferProductSpecifiesAndAdditionsModel extends Equatable{
  final Map<String, Map<String, Map<String,double>>> selectedOfferProductSelectedAdditions;
  final Map<String,Map<String,Map<String,String>>> selectedOfferProductSelectedSpecifies;
  final int? openedSpecificsAndAdditions;
  final bool startLoading;

  const SelectedOfferProductSpecifiesAndAdditionsModel({
    required this.selectedOfferProductSelectedAdditions,
    required this.selectedOfferProductSelectedSpecifies,
    required this.openedSpecificsAndAdditions,
    required this.startLoading,
  });

  @override
  List<Object?> get props => [
    selectedOfferProductSelectedAdditions,
    selectedOfferProductSelectedSpecifies,
    openedSpecificsAndAdditions,
    startLoading,
  ];
}