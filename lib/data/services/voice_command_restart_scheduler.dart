import 'dart:async';

class VoiceCommandRestartScheduler {
  Timer? _timer;
  Duration _delay = const Duration(milliseconds: 300);

  void schedule({required bool failed, required void Function() restart}) {
    if (_timer?.isActive == true) return;
    final delay = _delay;
    if (failed) {
      _delay = Duration(
        milliseconds: (_delay.inMilliseconds * 2).clamp(300, 3000).toInt(),
      );
    }
    _timer = Timer(delay, () {
      _timer = null;
      restart();
    });
  }

  void reset() => _delay = const Duration(milliseconds: 300);

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
