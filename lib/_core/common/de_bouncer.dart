import 'dart:async';

final class DeBouncer {
  final Duration duration;

  final bool immediateFirstRun;

  Timer? _timer;

  bool get isRunning => _timer?.isActive ?? false;

  DeBouncer([Duration? duration]) : duration = duration ?? const Duration(milliseconds: 300), immediateFirstRun = false;

  Future<R> run<R>(FutureOr<R> Function() action, {bool? immediateFirstRun}) {
    immediateFirstRun ??= this.immediateFirstRun;
    final completer = Completer<R>();
    if (immediateFirstRun && !isRunning) {
      _timer?.cancel();

      _timer = Timer(duration, () {});
      return _runAction<R>(action, completer);
    }

    _timer?.cancel();
    _timer = Timer(duration, () => _runAction<R>(action, completer));

    return completer.future;
  }

  Future<R> _runAction<R>(FutureOr<R> Function() action, Completer<R> completer) {
    final FutureOr<R> result = action();
    if (result is Future<R>) {
      result.then((result) => completer.complete(result)).catchError((Object e) => completer.completeError(e));
      return completer.future;
    }

    completer.complete(result);
    return completer.future;
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
