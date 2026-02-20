import 'package:equatable/equatable.dart';

class CounterModel extends Equatable{
  final int counter;
  final bool startLoading;

  const CounterModel({required this.counter,required this.startLoading});

  @override
  List<Object?> get props => [
    counter,
    startLoading,
  ];
}