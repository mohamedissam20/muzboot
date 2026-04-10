import 'package:equatable/equatable.dart';

class AdditionsModel extends Equatable{
  final List<String> selectedAdditions;
  final bool startLoading;

  const AdditionsModel({required this.selectedAdditions,required this.startLoading});

  @override
  List<Object?> get props => [
    selectedAdditions,
    startLoading,
  ];
}