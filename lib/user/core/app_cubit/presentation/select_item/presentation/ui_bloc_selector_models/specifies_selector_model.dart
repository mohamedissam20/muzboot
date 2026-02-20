import 'package:equatable/equatable.dart';

class SpecifiesModel extends Equatable{
  final Map<String,int> selectedSpecifies;
  final bool startLoading;

  const SpecifiesModel({required this.selectedSpecifies,required this.startLoading});

  @override
  List<Object?> get props => [
    selectedSpecifies,
    startLoading,
  ];
}
