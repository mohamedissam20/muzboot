import 'dart:developer' as developer;

import 'package:bloc/bloc.dart';

class MyBlocObserver extends BlocObserver {
  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    developer.log(
      '🔹 onCreate: ${bloc.runtimeType} id=${identityHashCode(bloc)}',
    );
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    developer.log(
      '🔸 onChange: ${bloc.runtimeType} '
      '${change.currentState.runtimeType} -> ${change.nextState.runtimeType}',
    );
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    developer.log(
      '⚪ onClose: ${bloc.runtimeType} id=${identityHashCode(bloc)}',
    );
  }
}
