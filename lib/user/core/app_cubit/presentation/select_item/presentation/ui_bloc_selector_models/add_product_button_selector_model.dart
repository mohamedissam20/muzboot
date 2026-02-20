import 'package:equatable/equatable.dart';

class AddButtonModel extends Equatable{
  final int selectedSpecifiesLength;
  final bool startLoading;

  const AddButtonModel({required this.selectedSpecifiesLength,required this.startLoading,});

  @override
  List<Object?> get props => [
    selectedSpecifiesLength,
    startLoading,
  ];
}
