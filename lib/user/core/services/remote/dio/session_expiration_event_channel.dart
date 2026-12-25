import 'dart:async';

import 'package:shopping/user/core/failures/failure.dart';

class SessionExpirationEventChannel {
  final StreamController<Failure> eventController =
      StreamController<Failure>.broadcast();

  Stream<Failure> get events => eventController.stream;

  void notifySessionExpired(Failure failure) {
    if (eventController.isClosed) {
      return;
    }

    eventController.add(failure);
  }

  Future<void> close() {
    return eventController.close();
  }
}
