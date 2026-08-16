import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Keeps only the latest event, cancelling an in-flight handler so a slower
/// previous request cannot overwrite newer results.
EventTransformer<E> restartable<E>() {
  return (events, mapper) {
    return Stream<E>.multi((controller) {
      StreamSubscription<E>? mappedSubscription;

      final eventSubscription = events.listen(
        (event) {
          mappedSubscription?.cancel();
          mappedSubscription = mapper(
            event,
          ).listen(controller.addSync, onError: controller.addErrorSync);
        },
        onError: controller.addErrorSync,
        onDone: controller.closeSync,
      );

      controller.onCancel = () async {
        await mappedSubscription?.cancel();
        await eventSubscription.cancel();
      };
    });
  };
}
